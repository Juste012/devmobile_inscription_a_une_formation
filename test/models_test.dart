import 'package:devmobile_inscription_a_une_formation/models/formation.dart';
import 'package:devmobile_inscription_a_une_formation/models/inscrit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Formation', () {
    const formation = Formation(
      idFormation: 7,
      intitule: 'Flutter',
      dateDebut: '2026-01-15',
      prix: 25000,
      places: 12,
    );

    test("toMap inclut l'identifiant et tous les champs", () {
      expect(formation.toMap(), {
        'id_formation': 7,
        'intitule': 'Flutter',
        'date_debut': '2026-01-15',
        'prix': 25000,
        'places': 12,
      });
    });

    test("toMap omet l'identifiant nul (insertion SQLite)", () {
      const nouvelle = Formation(
        intitule: 'Anglais',
        dateDebut: '2026-02-01',
        prix: 100,
        places: 5,
      );
      expect(nouvelle.toMap().containsKey('id_formation'), isFalse);
    });

    test("fromMap reconstruit l'objet et convertit le prix en double", () {
      final lue = Formation.fromMap({
        'id_formation': 3,
        'intitule': 'Bureautique',
        'date_debut': '2026-03-10',
        'prix': 150,
        'places': 8,
      });
      expect(lue.idFormation, 3);
      expect(lue.intitule, 'Bureautique');
      expect(lue.dateDebut, '2026-03-10');
      expect(lue.prix, 150.0);
      expect(lue.places, 8);
    });

    test('fromMap conserve un prix décimal', () {
      final lue = Formation.fromMap({
        'id_formation': 4,
        'intitule': 'Design',
        'date_debut': '2026-04-01',
        'prix': 99.5,
        'places': 2,
      });
      expect(lue.prix, 99.5);
    });

    test('toMap / fromMap : aller-retour sans perte', () {
      final copie = Formation.fromMap(formation.toMap());
      expect(copie.idFormation, formation.idFormation);
      expect(copie.intitule, formation.intitule);
      expect(copie.dateDebut, formation.dateDebut);
      expect(copie.prix, formation.prix);
      expect(copie.places, formation.places);
    });

    test('copyWith remplace uniquement les champs fournis', () {
      final copie = formation.copyWith(places: 3);
      expect(copie.idFormation, 7);
      expect(copie.intitule, 'Flutter');
      expect(copie.dateDebut, '2026-01-15');
      expect(copie.prix, 25000);
      expect(copie.places, 3);
    });
  });

  group('Inscrit', () {
    test('toMap convertit aPaye en 1 (payé)', () {
      const inscrit = Inscrit(
        nom: 'Awa',
        telephone: '0102030405',
        aPaye: true,
        idFormation: 1,
      );
      expect(inscrit.toMap(), {
        'nom': 'Awa',
        'telephone': '0102030405',
        'a_paye': 1,
        'id_formation': 1,
      });
    });

    test('toMap convertit aPaye en 0 (impayé) et omet un id nul', () {
      const inscrit = Inscrit(
        nom: 'Bilal',
        telephone: '0607080910',
        idFormation: 2,
      );
      final map = inscrit.toMap();
      expect(map['a_paye'], 0);
      expect(map.containsKey('id_inscrit'), isFalse);
    });

    test('fromMap convertit 1/0 en booléen', () {
      final paye = Inscrit.fromMap({
        'id_inscrit': 5,
        'nom': 'Awa',
        'telephone': '0102030405',
        'a_paye': 1,
        'id_formation': 1,
      });
      final impaye = Inscrit.fromMap({
        'id_inscrit': 6,
        'nom': 'Bilal',
        'telephone': '0607080910',
        'a_paye': 0,
        'id_formation': 1,
      });
      expect(paye.aPaye, isTrue);
      expect(paye.idInscrit, 5);
      expect(impaye.aPaye, isFalse);
    });

    test('copyWith remplace uniquement les champs fournis', () {
      const inscrit = Inscrit(
        idInscrit: 5,
        nom: 'Awa',
        telephone: '0102030405',
        idFormation: 1,
      );
      final copie = inscrit.copyWith(aPaye: true);
      expect(copie.idInscrit, 5);
      expect(copie.nom, 'Awa');
      expect(copie.telephone, '0102030405');
      expect(copie.idFormation, 1);
      expect(copie.aPaye, isTrue);
    });
  });
}
