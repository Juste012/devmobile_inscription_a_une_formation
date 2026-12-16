import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/formation.dart';
import '../models/inscrit.dart';

/// Point d'accès unique à la base SQLite locale de l'application.
///
/// Toutes les autres couches (écrans, services) passent par
/// [DatabaseHelper.instance] : aucun écran n'écrit de SQL directement.
class DatabaseHelper {
  DatabaseHelper._privateConstructor();

  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static const String _databaseName = 'inscriptions_formation.db';
  static const int _databaseVersion = 1;

  /// Surcharge du nom de fichier, réservée aux tests.
  ///
  /// Jamais définie par l'application : elle permet aux tests d'intégration
  /// d'utiliser une base jetable au lieu des données réelles de l'utilisateur.
  static String? databaseNameOverride;

  static const String _formationTable = 'formation';
  static const String _inscritTable = 'inscrit';

  static Database? _database;

  /// Base de données ouverte (ouverte à la première utilisation).
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, databaseNameOverride ?? _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) async {
        // SQLite désactive les clés étrangères par défaut. Sans cette ligne,
        // le ON DELETE CASCADE de `inscrit` ne serait pas appliqué.
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_formationTable (
        id_formation INTEGER PRIMARY KEY AUTOINCREMENT,
        intitule TEXT NOT NULL,
        date_debut TEXT NOT NULL,
        prix REAL NOT NULL,
        places INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $_inscritTable (
        id_inscrit INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        telephone TEXT NOT NULL,
        a_paye INTEGER NOT NULL DEFAULT 0,
        id_formation INTEGER NOT NULL,
        FOREIGN KEY (id_formation)
          REFERENCES $_formationTable (id_formation)
          ON DELETE CASCADE
      )
    ''');
  }

  // ============================================================
  // CRUD FORMATIONS
  // ============================================================

  /// Insère une formation et retourne son identifiant généré.
  Future<int> insertFormation(Formation formation) async {
    final db = await database;
    return db.insert(_formationTable, formation.toMap());
  }

  /// Retourne toutes les formations, triées par date de début.
  Future<List<Formation>> getAllFormations() async {
    final db = await database;
    final maps = await db.query(_formationTable, orderBy: 'date_debut ASC');
    return maps.map(Formation.fromMap).toList();
  }

  /// Retourne une formation par son identifiant, ou `null` si absente.
  Future<Formation?> getFormationById(int idFormation) async {
    final db = await database;
    final maps = await db.query(
      _formationTable,
      where: 'id_formation = ?',
      whereArgs: [idFormation],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Formation.fromMap(maps.first);
  }

  /// Met à jour une formation existante et retourne le nombre de lignes modifiées.
  Future<int> updateFormation(Formation formation) async {
    final db = await database;
    return db.update(
      _formationTable,
      formation.toMap(),
      where: 'id_formation = ?',
      whereArgs: [formation.idFormation],
    );
  }

  /// Supprime une formation (et ses inscrits via ON DELETE CASCADE).
  Future<int> deleteFormation(int idFormation) async {
    final db = await database;
    return db.delete(
      _formationTable,
      where: 'id_formation = ?',
      whereArgs: [idFormation],
    );
  }

  // ============================================================
  // CRUD INSCRITS
  // ============================================================

  /// Insère un inscrit et retourne son identifiant généré.
  Future<int> insertInscrit(Inscrit inscrit) async {
    final db = await database;
    return db.insert(_inscritTable, inscrit.toMap());
  }

  /// Retourne les inscrits d'une formation, triés par nom.
  Future<List<Inscrit>> getInscritsByFormation(int idFormation) async {
    final db = await database;
    final maps = await db.query(
      _inscritTable,
      where: 'id_formation = ?',
      whereArgs: [idFormation],
      orderBy: 'nom ASC',
    );
    return maps.map(Inscrit.fromMap).toList();
  }

  /// Retourne un inscrit par son identifiant, ou `null` si absent.
  Future<Inscrit?> getInscritById(int idInscrit) async {
    final db = await database;
    final maps = await db.query(
      _inscritTable,
      where: 'id_inscrit = ?',
      whereArgs: [idInscrit],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Inscrit.fromMap(maps.first);
  }

  /// Met à jour un inscrit et retourne le nombre de lignes modifiées.
  Future<int> updateInscrit(Inscrit inscrit) async {
    final db = await database;
    return db.update(
      _inscritTable,
      inscrit.toMap(),
      where: 'id_inscrit = ?',
      whereArgs: [inscrit.idInscrit],
    );
  }

  /// Supprime un inscrit et retourne le nombre de lignes supprimées.
  Future<int> deleteInscrit(int idInscrit) async {
    final db = await database;
    return db.delete(
      _inscritTable,
      where: 'id_inscrit = ?',
      whereArgs: [idInscrit],
    );
  }

  // ============================================================
  // COMPTEURS (utilisés par le Module 4 pour les calculs)
  // ============================================================

  /// Nombre total d'inscrits à une formation.
  Future<int> countInscritsByFormation(int idFormation) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM $_inscritTable WHERE id_formation = ?',
      [idFormation],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Nombre d'inscrits ayant payé pour une formation.
  Future<int> countInscritsPayesByFormation(int idFormation) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM $_inscritTable '
      'WHERE id_formation = ? AND a_paye = 1',
      [idFormation],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Ferme la base (utile pour les tests et le nettoyage).
  Future<void> close() async {
    final db = _database;
    _database = null;
    await db?.close();
  }
}
