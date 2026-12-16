import 'package:devmobile_inscription_a_une_formation/database/database_helper.dart';
import 'package:devmobile_inscription_a_une_formation/models/formation.dart';
import 'package:devmobile_inscription_a_une_formation/models/inscrit.dart';
import 'package:devmobile_inscription_a_une_formation/services/formation_business_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  final helper = DatabaseHelper.instance;
  late FormationBusinessService service;

  setUpAll(() {
    // sqflite n'existe pas sur la machine hôte : on utilise SQLite via FFI.
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    // On déduit le chemin de la base ouverte par le helper : pas de nom
    // de fichier dupliqué dans les tests.
    final path = (await helper.database).path;
    await helper.close();
    await databaseFactory.deleteDatabase(path);
    service = FormationBusinessService();
  });

  tearDown(() async {
    await helper.close();
  });

  Formation formation({
    String intitule = 'Bureautique',
    String dateDebut = '2026-01-10',
    double prix = 25000,
    int places = 2,
  }) {
    return Formation(
      intitule: intitule,
      dateDebut: dateDebut,
      prix: prix,
      places: places,
    );
  }

  group('CRUD formation', () {
    test(
      'insert retourne un identifiant et getById relit la formation',
      () async {
        final id = await helper.insertFormation(formation());

        final lue = await helper.getFormationById(id);
        expect(lue, isNotNull);
        expect(lue!.idFormation, id);
        expect(lue.intitule, 'Bureautique');
        expect(lue.dateDebut, '2026-01-10');
        expect(lue.prix, 25000);
        expect(lue.places, 2);
      },
    );

    test('getAllFormations trie par date de début', () async {
      await helper.insertFormation(
        formation(intitule: 'B', dateDebut: '2026-03-01'),
      );
      await helper.insertFormation(
        formation(intitule: 'A', dateDebut: '2026-01-01'),
      );
      await helper.insertFormation(
        formation(intitule: 'C', dateDebut: '2026-02-01'),
      );

      final formations = await helper.getAllFormations();
      expect(formations.map((f) => f.intitule), ['A', 'C', 'B']);
    });

    test('update modifie la ligne existante', () async {
      final id = await helper.insertFormation(formation());
      final lue = (await helper.getFormationById(id))!;

      final modifiee = lue.copyWith(intitule: 'Bureautique avancée', places: 5);
      expect(await helper.updateFormation(modifiee), 1);

      final relue = (await helper.getFormationById(id))!;
      expect(relue.intitule, 'Bureautique avancée');
      expect(relue.places, 5);
    });

    test('delete supprime la formation', () async {
      final id = await helper.insertFormation(formation());
      expect(await helper.deleteFormation(id), 1);
      expect(await helper.getFormationById(id), isNull);
    });

    test(
      'update et delete sur un id inconnu ne touchent aucune ligne',
      () async {
        final inconnue = Formation(
          idFormation: 999,
          intitule: 'Fantôme',
          dateDebut: '2026-01-01',
          prix: 1,
          places: 1,
        );
        expect(await helper.updateFormation(inconnue), 0);
        expect(await helper.deleteFormation(999), 0);
        expect(await helper.getFormationById(999), isNull);
      },
    );
  });

  group('CRUD inscrit', () {
    test('insert, getById et filtrage par formation', () async {
      final formationA = await helper.insertFormation(formation(intitule: 'A'));
      final formationB = await helper.insertFormation(formation(intitule: 'B'));

      final idAwa = await helper.insertInscrit(
        Inscrit(nom: 'Awa', telephone: '0102030405', idFormation: formationA),
      );
      await helper.insertInscrit(
        Inscrit(nom: 'Bilal', telephone: '0607080910', idFormation: formationA),
      );
      await helper.insertInscrit(
        Inscrit(nom: 'Chloé', telephone: '0708091011', idFormation: formationB),
      );

      final inscritsA = await helper.getInscritsByFormation(formationA);
      expect(inscritsA.map((i) => i.nom), ['Awa', 'Bilal']);

      final awa = await helper.getInscritById(idAwa);
      expect(awa, isNotNull);
      expect(awa!.telephone, '0102030405');
      expect(awa.idFormation, formationA);
      expect(awa.aPaye, isFalse);
    });

    test('update bascule le statut de paiement', () async {
      final idFormation = await helper.insertFormation(formation());
      final idInscrit = await helper.insertInscrit(
        Inscrit(nom: 'Awa', telephone: '0102030405', idFormation: idFormation),
      );

      final inscrit = (await helper.getInscritById(idInscrit))!;
      expect(await helper.updateInscrit(inscrit.copyWith(aPaye: true)), 1);

      expect((await helper.getInscritById(idInscrit))!.aPaye, isTrue);
    });

    test('delete retire un inscrit', () async {
      final idFormation = await helper.insertFormation(formation());
      final idInscrit = await helper.insertInscrit(
        Inscrit(nom: 'Awa', telephone: '0102030405', idFormation: idFormation),
      );

      expect(await helper.deleteInscrit(idInscrit), 1);
      expect(await helper.getInscritById(idInscrit), isNull);
      expect(await helper.countInscritsByFormation(idFormation), 0);
    });
  });

  group('compteurs', () {
    test('compte les inscrits et les inscrits ayant payé', () async {
      final idFormation = await helper.insertFormation(formation());
      await helper.insertInscrit(
        Inscrit(
          nom: 'Awa',
          telephone: '0102030405',
          aPaye: true,
          idFormation: idFormation,
        ),
      );
      await helper.insertInscrit(
        Inscrit(
          nom: 'Bilal',
          telephone: '0607080910',
          aPaye: true,
          idFormation: idFormation,
        ),
      );
      await helper.insertInscrit(
        Inscrit(
          nom: 'Chloé',
          telephone: '0708091011',
          idFormation: idFormation,
        ),
      );

      expect(await helper.countInscritsByFormation(idFormation), 3);
      expect(await helper.countInscritsPayesByFormation(idFormation), 2);
    });

    test('retourne 0 pour une formation sans inscrit', () async {
      final idFormation = await helper.insertFormation(formation());
      expect(await helper.countInscritsByFormation(idFormation), 0);
      expect(await helper.countInscritsPayesByFormation(idFormation), 0);
    });
  });

  group('intégrité référentielle', () {
    test('ON DELETE CASCADE supprime les inscrits de la formation', () async {
      final idFormation = await helper.insertFormation(formation());
      await helper.insertInscrit(
        Inscrit(nom: 'Awa', telephone: '0102030405', idFormation: idFormation),
      );
      await helper.insertInscrit(
        Inscrit(
          nom: 'Bilal',
          telephone: '0607080910',
          idFormation: idFormation,
        ),
      );
      expect(await helper.countInscritsByFormation(idFormation), 2);

      await helper.deleteFormation(idFormation);

      // Si la clé étrangère n'était pas active, les inscrits orphelins resteraient.
      expect(await helper.countInscritsByFormation(idFormation), 0);
    });

    test('refuse un inscrit rattaché à une formation inexistante', () async {
      await expectLater(
        helper.insertInscrit(
          Inscrit(nom: 'Orphelin', telephone: '0000000000', idFormation: 9999),
        ),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('FormationBusinessService', () {
    Future<int> seedFormation({int places = 2, double prix = 25000}) {
      return helper.insertFormation(
        Formation(
          intitule: 'Flutter',
          dateDebut: '2026-01-15',
          prix: prix,
          places: places,
        ),
      );
    }

    Future<int> seedInscrit(int idFormation, {required bool aPaye}) {
      return helper.insertInscrit(
        Inscrit(
          nom: 'Inscrit',
          telephone: '0102030405',
          aPaye: aPaye,
          idFormation: idFormation,
        ),
      );
    }

    test('statsForFormation combine la formation et les compteurs', () async {
      final id = await seedFormation(places: 5, prix: 1000);
      await seedInscrit(id, aPaye: true);
      await seedInscrit(id, aPaye: true);
      await seedInscrit(id, aPaye: false);

      final stats = await service.statsForFormation(id);

      expect(stats.formation.idFormation, id);
      expect(stats.inscrits, 3);
      expect(stats.payes, 2);
      expect(stats.placesRestantes, 2);
      expect(stats.complete, isFalse);
      expect(stats.montantEncaisse, 2000);
      expect(stats.tauxPaiement, closeTo(2 / 3, 1e-9));
    });

    test('places restantes, complet et blocage d’inscription', () async {
      final id = await seedFormation(places: 2);
      expect(await service.getPlacesRestantes(id), 2);
      expect(await service.estComplete(id), isFalse);
      expect(await service.peutInscrire(id), isTrue);

      await seedInscrit(id, aPaye: false);
      await seedInscrit(id, aPaye: false);

      expect(await service.getPlacesRestantes(id), 0);
      expect(await service.estComplete(id), isTrue);
      expect(await service.peutInscrire(id), isFalse);
    });

    test('getMontantEncaisse = inscrits payés × prix', () async {
      final id = await seedFormation(prix: 1500);
      await seedInscrit(id, aPaye: true);
      await seedInscrit(id, aPaye: false);

      expect(await service.getMontantEncaisse(id), 1500);
    });

    test('allFormationStats retourne toutes les formations', () async {
      final a = await seedFormation(places: 3);
      final b = await seedFormation(places: 4);
      await seedInscrit(a, aPaye: true);

      final stats = await service.allFormationStats();

      expect(stats, hasLength(2));
      expect(stats.map((s) => s.formation.idFormation), containsAll([a, b]));
    });

    test('une formation inconnue lève FormationIntrouvableException', () async {
      await expectLater(
        service.statsForFormation(999),
        throwsA(isA<FormationIntrouvableException>()),
      );
    });
  });
}
