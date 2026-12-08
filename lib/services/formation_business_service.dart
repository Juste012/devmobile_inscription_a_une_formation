import '../database/database_helper.dart';
import '../models/formation.dart';

/// Statistiques calculées d'une formation.
///
/// Objet pur (aucune dépendance à SQLite) : les règles métier restent
/// testables sans base de données.
class FormationStats {
  const FormationStats({
    required this.formation,
    required this.inscrits,
    required this.payes,
  });

  final Formation formation;
  final int inscrits;
  final int payes;

  /// Places restantes : `places - inscrits`, borné à zéro (jamais négatif).
  int get placesRestantes =>
      (formation.places - inscrits).clamp(0, formation.places);

  bool get complete => placesRestantes == 0;

  /// Montant encaissé : prix × nombre d'inscrits ayant payé.
  double get montantEncaisse => payes * formation.prix;

  /// Part des inscrits ayant payé, entre 0 et 1.
  double get tauxPaiement => inscrits == 0 ? 0 : payes / inscrits;
}

/// Règles métier d'inscription, pures et testables sans base de données.
abstract final class InscriptionRules {
  static final RegExp _telephone = RegExp(r'^[0-9+() -]{8,}$');

  /// Une formation accepte encore des inscrits s'il reste des places.
  static bool peutInscrire({
    required Formation formation,
    required int inscritsActuels,
  }) {
    return inscritsActuels < formation.places;
  }

  /// Message d'erreur si l'inscrit est invalide, `null` si tout est correct.
  static String? validerInscrit({
    required String nom,
    required String telephone,
  }) {
    if (nom.trim().isEmpty) {
      return "Le nom de l'inscrit est obligatoire.";
    }
    if (!_telephone.hasMatch(telephone.trim())) {
      return 'Le numéro de téléphone est invalide (8 chiffres minimum).';
    }
    return null;
  }
}

/// Levée quand une formation demandée n'existe pas en base.
class FormationIntrouvableException implements Exception {
  const FormationIntrouvableException(this.idFormation);

  final int idFormation;

  @override
  String toString() => 'Formation introuvable : id=$idFormation';
}

/// Service métier du module 4 : combine [DatabaseHelper] et les règles pures.
///
/// Contrat partagé avec les modules 2 et 3 :
/// [getPlacesRestantes], [estComplete], [peutInscrire], [getMontantEncaisse].
class FormationBusinessService {
  FormationBusinessService({DatabaseHelper? database})
    : _database = database ?? DatabaseHelper.instance;

  final DatabaseHelper _database;

  /// Statistiques complètes d'une formation.
  ///
  /// Lève [FormationIntrouvableException] si l'identifiant n'existe pas.
  Future<FormationStats> statsForFormation(int idFormation) async {
    final formation = await _database.getFormationById(idFormation);
    if (formation == null) {
      throw FormationIntrouvableException(idFormation);
    }
    final inscrits = await _database.countInscritsByFormation(idFormation);
    final payes = await _database.countInscritsPayesByFormation(idFormation);
    return FormationStats(
      formation: formation,
      inscrits: inscrits,
      payes: payes,
    );
  }

  /// Statistiques de toutes les formations, dans l'ordre de la base.
  Future<List<FormationStats>> allFormationStats() async {
    final formations = await _database.getAllFormations();
    final stats = <FormationStats>[];
    for (final formation in formations) {
      final id = formation.idFormation;
      if (id == null) continue;
      stats.add(await statsForFormation(id));
    }
    return stats;
  }

  /// Nombre de places restantes pour une formation.
  Future<int> getPlacesRestantes(int idFormation) async {
    return (await statsForFormation(idFormation)).placesRestantes;
  }

  /// `true` quand la formation n'a plus aucune place.
  Future<bool> estComplete(int idFormation) async {
    return (await statsForFormation(idFormation)).complete;
  }

  /// `false` quand la formation est complète : l'inscription doit être refusée.
  Future<bool> peutInscrire(int idFormation) async {
    return !(await estComplete(idFormation));
  }

  /// Montant total encaissé pour une formation (inscrits payés × prix).
  Future<double> getMontantEncaisse(int idFormation) async {
    return (await statsForFormation(idFormation)).montantEncaisse;
  }
}
