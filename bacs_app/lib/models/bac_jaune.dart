class BacJaune {
  String? id; // UUID côté Laravel
  String? numero;
  String? type;
  String? nom;
  String? commune;
  String? secteur;
  String? typeDechets;
  String? dateCollecte;
  String? dateSensibilisation;
  String? constat;
  String? remarque;
  String? agents;
  String? avisDePassage;
  String? dateArchivage;
  String? status; // vient dans les updates ou GET
  bool synced; // uniquement local

  BacJaune({
    this.id,
    this.numero,
    this.type,
    this.nom,
    this.commune,
    this.secteur,
    this.typeDechets,
    this.dateCollecte,
    this.dateSensibilisation,
    this.constat,
    this.remarque,
    this.agents,
    this.avisDePassage,
    this.dateArchivage,
    this.status,
    this.synced = false,
  });

Map<String, dynamic> toMap() => {
  'id': id,
  'numero': numero,
  'type': type,
  'nom': nom,
  'commune': commune,
  'secteur': secteur,
  'type_dechets': typeDechets,
  'date_collecte': dateCollecte,
  'date_sensibilisation': dateSensibilisation,
  'constat': constat,
  'remarque': remarque,
  'agents': agents,
  'avis_de_passage': avisDePassage,
  'date_archivage': dateArchivage,
  'status': status,
};


  static BacJaune fromMap(Map<String, dynamic> map) => BacJaune(
    id: map['id']?.toString(),
    numero: map['numero'],
    type: map['type'],
    nom: map['nom'],
    commune: map['commune'],
    secteur: map['secteur'],
    typeDechets: map['type_dechets'],
    dateCollecte: map['date_collecte'],
    dateSensibilisation: map['date_sensibilisation'],
    constat: map['constat'],
    remarque: map['remarque'],
    agents: map['agents'],
    avisDePassage: map['avis_de_passage'],
    dateArchivage: map['date_archivage'],
    status: map['status'],
    synced: false, // toujours false sauf si synchronisé localement
  );
}
