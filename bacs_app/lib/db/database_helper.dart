import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/bac_jaune.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _db;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'bacs.db');

    return await openDatabase(
      path,
      version: 2, // ⬅️ mise à jour ici
      onCreate: (db, version) async {
        await db.execute(_createBacsTableSQL());
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.execute('DROP TABLE IF EXISTS bacs');
        await db.execute(_createBacsTableSQL());
      },
    );
  }

  String _createBacsTableSQL() {
    return '''
      CREATE TABLE bacs (
        id TEXT PRIMARY KEY,
        numero TEXT,
        type TEXT,
        nom TEXT,
        commune TEXT,
        secteur TEXT,
        type_dechets TEXT,
        date_collecte TEXT,
        date_sensibilisation TEXT,
        constat TEXT,
        remarque TEXT,
        agents TEXT,
        avis_de_passage TEXT,
        date_archivage TEXT,
        status TEXT,
        synced INTEGER
      )
    ''';
  }

  // ➕ Insert un bac
  Future<int> insertBac(BacJaune bac) async {
    final db = await database;
    return await db.insert(
      'bacs',
      bac.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // 📥 Récupère tous les bacs
  Future<List<BacJaune>> getAllBacs() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('bacs');
    return List.generate(maps.length, (i) => BacJaune.fromMap(maps[i]));
  }

  // 📤 Récupère les bacs non synchronisés
  Future<List<BacJaune>> getUnsynced() async {
    final db = await database;
    final maps = await db.query('bacs', where: 'synced = 0');
    return List.generate(maps.length, (i) => BacJaune.fromMap(maps[i]));
  }

  // ✅ Marque comme synchronisé
  Future<void> markAsSynced(String id) async {
    final db = await database;
    await db.update(
      'bacs',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // 🔍 Récupère un bac par ID
  Future<BacJaune?> getById(String id) async {
    final db = await database;
    final res = await db.query(
      'bacs',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (res.isNotEmpty) {
      return BacJaune.fromMap(res.first);
    }
    return null;
  }

  // 🛠 Met à jour un bac existant
  Future<void> updateBac(BacJaune bac) async {
    final db = await database;
    await db.update(
      'bacs',
      bac.toMap(),
      where: 'id = ?',
      whereArgs: [bac.id],
    );
  }

  // 🔁 Insert ou update automatiquement
  Future<void> insertOrUpdateBac(BacJaune bac) async {
    if (bac.id == null) return;
    final existing = await getById(bac.id!);
    if (existing == null) {
      await insertBac(bac);
    } else {
      await updateBac(bac);
    }
  }

  // ❌ Supprime un bac local
  Future<void> deleteBac(String id) async {
    final db = await database;
    await db.delete(
      'bacs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
