import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/bac_jaune.dart';
import '../db/database_helper.dart';

class SyncService {
  static const apiUrl = 'http://192.168.112.94:8000/api/bacs'; // 🔁 adapte si besoin
  static final db = DatabaseHelper();

  // ⬇️ Récupère les données depuis Laravel
  static Future<List<BacJaune>> fetchFromApi() async {
    try {
      final res = await http.get(Uri.parse(apiUrl));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => BacJaune.fromMap(e)).toList();
      } else {
        throw Exception("Erreur API ${res.statusCode}");
      }
    } catch (e) {
      print("❌ Erreur lors du fetch : $e");
      return [];
    }
  }

  // ⬆️ Envoie les bacs non synchronisés (POST ou PUT selon cas)
  static Future<void> syncUp() async {
    final unsynced = await db.getUnsynced();

    for (final bac in unsynced) {
      if (bac.id == null) {
        print("❌ Bac sans ID, impossible de sync");
        continue;
      }

      final existsRemotely = await checkIfExistsRemotely(bac.id!);

      try {
        final uri = existsRemotely
            ? Uri.parse('$apiUrl/${bac.id}') // PUT si déjà existant
            : Uri.parse(apiUrl); // POST si nouveau

        final response = existsRemotely
            ? await http.put(uri,
                headers: {'Content-Type': 'application/json'},
                body: jsonEncode(bac.toMap()),
              )
            : await http.post(uri,
                headers: {'Content-Type': 'application/json'},
                body: jsonEncode(bac.toMap()),
              );

        if (response.statusCode == 200 || response.statusCode == 201) {
          await db.markAsSynced(bac.id!);
          print("✅ Bac ${bac.id} synchronisé (${existsRemotely ? 'PUT' : 'POST'})");
        } else {
          print("⚠️ Échec sync bac ${bac.id} → Code: ${response.statusCode}");
        }
      } catch (e) {
        print("❌ Erreur sync bac ${bac.id} : $e");
      }
    }
  }

  // 🔄 Sync vers SQLite local depuis API Laravel
  static Future<void> syncDown() async {
    final remoteBacs = await fetchFromApi();
    print("📦 ${remoteBacs.length} bacs récupérés depuis l’API");

    for (final bac in remoteBacs) {
      print("➡️ bac reçu : ${bac.toMap()}");

      if (bac.id != null) {
        final exists = await db.getById(bac.id!);
        if (exists == null) {
          print("🟢 Nouveau bac ajouté");
          await db.insertBac(bac);
        } else {
          print("🟡 Bac existant, mise à jour");
          await db.updateBac(bac);
        }
      } else {
        print("❌ Ignoré car pas d’ID");
      }
    }
  }

  // 🔁 Met à jour 1 bac spécifique via API (PUT)
  static Future<void> updateSingleBac(BacJaune bac) async {
    if (bac.id == null) return;

    try {
      final res = await http.put(
        Uri.parse('$apiUrl/${bac.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(bac.toMap()),
      );

      if (res.statusCode == 200) {
        print("✅ Bac ${bac.id} mis à jour via PUT");
        await db.markAsSynced(bac.id!);
      } else {
        print("❌ PUT échoué pour ${bac.id} : ${res.statusCode}");
      }
    } catch (e) {
      print("❌ Exception PUT bac ${bac.id} : $e");
    }
  }

  // 🔍 Vérifie si le bac existe déjà sur le serveur
  static Future<bool> checkIfExistsRemotely(String id) async {
    try {
      final res = await http.get(Uri.parse('$apiUrl/$id'));
      return res.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
