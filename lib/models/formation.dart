/// Modèle représentant une formation proposée par le centre.
///
/// Correspond à la table `formation` :
/// id_formation, intitule, date_debut, prix, places.
class Formation {
  final int? idFormation;
  final String intitule;

  /// Date de début au format `YYYY-MM-DD`.
  final String dateDebut;
  final double prix;
  final int places;

  const Formation({
    this.idFormation,
    required this.intitule,
    required this.dateDebut,
    required this.prix,
    required this.places,
  });

  /// Convertit l'objet en ligne SQLite.
  ///
  /// L'identifiant est omis lorsqu'il est nul : SQLite le génère alors
  /// automatiquement (AUTOINCREMENT) lors de l'insertion.
  Map<String, dynamic> toMap() {
    return {
      if (idFormation != null) 'id_formation': idFormation,
      'intitule': intitule,
      'date_debut': dateDebut,
      'prix': prix,
      'places': places,
    };
  }

  /// Reconstruit un objet à partir d'une ligne SQLite.
  factory Formation.fromMap(Map<String, dynamic> map) {
    return Formation(
      idFormation: map['id_formation'] as int?,
      intitule: map['intitule'] as String,
      dateDebut: map['date_debut'] as String,
      prix: (map['prix'] as num).toDouble(),
      places: map['places'] as int,
    );
  }

  /// Copie l'objet en remplaçant uniquement les champs fournis.
  ///
  /// Très pratique pour pré-remplir le formulaire de modification.
  Formation copyWith({
    int? idFormation,
    String? intitule,
    String? dateDebut,
    double? prix,
    int? places,
  }) {
    return Formation(
      idFormation: idFormation ?? this.idFormation,
      intitule: intitule ?? this.intitule,
      dateDebut: dateDebut ?? this.dateDebut,
      prix: prix ?? this.prix,
      places: places ?? this.places,
    );
  }
}
