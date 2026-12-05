/// Modèle représentant une personne inscrite à une formation.
///
/// Correspond à la table `inscrit` :
/// id_inscrit, nom, telephone, a_paye, id_formation.
class Inscrit {
  final int? idInscrit;
  final String nom;
  final String telephone;

  /// SQLite ne possède pas de type booléen : `aPaye` est stocké
  /// sous forme d'entier (1 = payé, 0 = non payé).
  final bool aPaye;
  final int idFormation;

  const Inscrit({
    this.idInscrit,
    required this.nom,
    required this.telephone,
    this.aPaye = false,
    required this.idFormation,
  });

  /// Convertit l'objet en ligne SQLite (booléen -> 1/0).
  Map<String, dynamic> toMap() {
    return {
      if (idInscrit != null) 'id_inscrit': idInscrit,
      'nom': nom,
      'telephone': telephone,
      'a_paye': aPaye ? 1 : 0,
      'id_formation': idFormation,
    };
  }

  /// Reconstruit un objet à partir d'une ligne SQLite (1/0 -> booléen).
  factory Inscrit.fromMap(Map<String, dynamic> map) {
    return Inscrit(
      idInscrit: map['id_inscrit'] as int?,
      nom: map['nom'] as String,
      telephone: map['telephone'] as String,
      aPaye: (map['a_paye'] as int) == 1,
      idFormation: map['id_formation'] as int,
    );
  }

  /// Copie l'objet en remplaçant uniquement les champs fournis.
  Inscrit copyWith({
    int? idInscrit,
    String? nom,
    String? telephone,
    bool? aPaye,
    int? idFormation,
  }) {
    return Inscrit(
      idInscrit: idInscrit ?? this.idInscrit,
      nom: nom ?? this.nom,
      telephone: telephone ?? this.telephone,
      aPaye: aPaye ?? this.aPaye,
      idFormation: idFormation ?? this.idFormation,
    );
  }
}
