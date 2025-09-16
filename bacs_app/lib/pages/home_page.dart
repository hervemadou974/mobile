import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/bac_jaune.dart';
import '../services/sync_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final db = DatabaseHelper();
  final formKey = GlobalKey<FormState>();
  final searchController = TextEditingController();
  List<BacJaune> bacs = [];
  List<BacJaune> filtered = [];
  late BacJaune draft;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    final list = await db.getAllBacs();
    setState(() {
      bacs = list;
      filtered = list;
    });
  }

  void filter(String value) {
    setState(() {
      filtered = bacs.where((b) =>
        (b.nom ?? '').toLowerCase().contains(value.toLowerCase()) ||
        (b.commune ?? '').toLowerCase().contains(value.toLowerCase()) ||
        (b.numero ?? '').toLowerCase().contains(value.toLowerCase())
      ).toList();
    });
  }

  Future<void> addBac() async {
    if (formKey.currentState!.validate()) {
      await db.insertBac(draft);
      Navigator.pop(context);
      refresh();
    }
  }

  void showAddDialog() {
    draft = BacJaune(
      numero: '',
      type: '',
      nom: '',
      commune: '',
      secteur: '',
      typeDechets: '',
      dateCollecte: DateTime.now().toIso8601String().substring(0, 10),
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Ajouter un refus"),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                buildTextField("Numéro", onChanged: (v) => draft.numero = v, required: true),
                buildTextField("Type", onChanged: (v) => draft.type = v),
                buildTextField("Nom", onChanged: (v) => draft.nom = v),
                buildTextField("Commune", onChanged: (v) => draft.commune = v),
                buildTextField("Secteur", onChanged: (v) => draft.secteur = v),
                buildTextField("Déchets", onChanged: (v) => draft.typeDechets = v),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
          ElevatedButton(onPressed: addBac, child: const Text("Enregistrer")),
        ],
      ),
    );
  }

  void showEditDialog(BacJaune bac) {
    final remarque = TextEditingController(text: bac.remarque ?? '');
    final constat = TextEditingController(text: bac.constat ?? '');
    final agents = TextEditingController(text: bac.agents ?? '');
    final avis = TextEditingController(text: bac.avisDePassage ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Modifier ou supprimer"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              buildTextField("Remarque", controller: remarque),
              buildTextField("Constat", controller: constat),
              buildTextField("Agent", controller: agents),
              buildTextField("Avis de passage", controller: avis),
            ],
          ),
        ),
        actions: [
          // 🗑 Supprimer
          TextButton(
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text("Confirmation"),
                  content: const Text("Supprimer ce refus ?"),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Non")),
                    ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Oui")),
                  ],
                ),
              );

              if (confirm == true && bac.id != null) {
                await db.deleteBac(bac.id!);
                Navigator.pop(context);
                refresh();
              }
            },
            child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
          ),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
          ElevatedButton(
            onPressed: () async {
              final changed = remarque.text != (bac.remarque ?? '') ||
                  constat.text != (bac.constat ?? '') ||
                  agents.text != (bac.agents ?? '') ||
                  avis.text != (bac.avisDePassage ?? '');

              if (!changed) return Navigator.pop(context);

              bac.remarque = remarque.text;
              bac.constat = constat.text;
              bac.agents = agents.text;
              bac.avisDePassage = avis.text;
              bac.synced = false;

              await db.updateBac(bac);
              await SyncService.updateSingleBac(bac);
              await db.markAsSynced(bac.id!);
              Navigator.pop(context);
              refresh();
            },
            child: const Text("Mettre à jour"),
          ),
        ],
      ),
    );
  }

  Widget buildTextField(
    String label, {
    TextEditingController? controller,
    void Function(String)? onChanged,
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: controller,
        onChanged: onChanged,
        validator: required ? (v) => (v == null || v.isEmpty) ? "Obligatoire" : null : null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Future<void> syncUp() async {
    await SyncService.syncUp();
    refresh();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Données envoyées à l'API")),
    );
  }

  Future<void> syncDown() async {
    await SyncService.syncDown();
    refresh();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("⬇️ Données récupérées de l'API")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Refus de bac jaune"),
        actions: [
          IconButton(icon: const Icon(Icons.cloud_upload), onPressed: syncUp),
          IconButton(icon: const Icon(Icons.cloud_download), onPressed: syncDown),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: searchController,
              onChanged: filter,
              decoration: InputDecoration(
                hintText: "Rechercher par nom, commune ou numéro",
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text("Aucun refus trouvé"))
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final bac = filtered[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        elevation: 3,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: CircleAvatar(
                            backgroundColor: Colors.amber,
                            child: Icon(Icons.recycling, color: Colors.black),
                          ),
                          title: Text(
                            "${bac.nom} (${bac.numero})",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text("${bac.commune} • ${bac.typeDechets}"),
                          trailing: Icon(
                            bac.synced ? Icons.check_circle : Icons.sync_problem,
                            color: bac.synced ? Colors.green : Colors.red,
                          ),
                          onTap: () => showEditDialog(bac),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: showAddDialog,
        icon: const Icon(Icons.add),
        label: const Text("Nouveau"),
      ),
    );
  }
}
