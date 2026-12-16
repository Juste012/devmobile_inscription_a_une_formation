// Test de bout en bout sur appareil/émulateur réel : vérifie SQLite, la
// navigation, la bascule de paiement et le blocage quand la formation est
// complète.
import 'package:devmobile_inscription_a_une_formation/database/database_helper.dart';
import 'package:devmobile_inscription_a_une_formation/main.dart';
import 'package:devmobile_inscription_a_une_formation/models/formation.dart';
import 'package:devmobile_inscription_a_une_formation/models/inscrit.dart';
import 'package:devmobile_inscription_a_une_formation/widgets/common_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final helper = DatabaseHelper.instance;
  late String dbPath;

  setUpAll(() {
    // Base jetable : les données réelles de l'application ne sont pas touchées.
    DatabaseHelper.databaseNameOverride =
        'inscriptions_formation_integration.db';
  });

  setUp(() async {
    dbPath = (await helper.database).path;
    await helper.close();
    await deleteDatabase(dbPath);
  });

  tearDown(() async {
    await helper.close();
  });

  tearDownAll(() async {
    await deleteDatabase(dbPath);
    DatabaseHelper.databaseNameOverride = null;
  });

  /// Pompe jusqu'à ce que [finder] trouve un widget (10 s maximum).
  ///
  /// Plus fiable que `pumpAndSettle` : les opérations SQLite sont asynchrones
  /// et peuvent se terminer après la fin des animations.
  Future<void> pumpUntil(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (finder.evaluate().isNotEmpty) return;
    }
    fail('Widget introuvable après 10 s : $finder');
  }

  /// Attend la fin d'une transition de route (le spinner de chargement empêche
  /// d'utiliser `pumpAndSettle`).
  Future<void> finishTransition(WidgetTester tester) {
    return tester.pump(const Duration(milliseconds: 400));
  }

  /// Ouvre la liste des inscrits depuis l'écran des formations.
  Future<void> openInscrits(WidgetTester tester) async {
    await tester.tap(find.text('Inscrits'));
    await pumpUntil(tester, find.text('Inscrit')); // FAB de l'écran inscrits
    await finishTransition(tester);
  }

  Finder montantInBanner(String montant) => find.descendant(
    of: find.byType(ResumeFinancierBanner),
    matching: find.text(montant),
  );

  Future<int> seedFormation({int places = 2, double prix = 25000}) {
    return helper.insertFormation(
      Formation(
        intitule: 'Flutter',
        dateDebut: '2026-12-20',
        prix: prix,
        places: places,
      ),
    );
  }

  Future<int> seedInscrit(int idFormation, {bool aPaye = false}) {
    return helper.insertInscrit(
      Inscrit(
        nom: 'Awa',
        telephone: '0102030405',
        aPaye: aPaye,
        idFormation: idFormation,
      ),
    );
  }

  testWidgets('liste, navigation et bascule de paiement', (tester) async {
    final id = await seedFormation(places: 2);
    await seedInscrit(id, aPaye: true);

    await tester.pumpWidget(const InscriptionFormationApp());
    await pumpUntil(tester, find.text('Flutter'));

    // La formation et son badge de places restantes sont affichés.
    expect(find.text('1 place restante'), findsOneWidget);

    await openInscrits(tester);

    expect(find.text('Awa'), findsOneWidget);
    expect(find.text('0102030405'), findsOneWidget);
    expect(find.text('Payé'), findsOneWidget);
    expect(montantInBanner('25 000,00'), findsOneWidget);

    // Bascule du paiement : la base et le bandeau sont recalculés.
    await tester.tap(find.byType(Checkbox));
    await pumpUntil(tester, find.text('Impayé'));

    expect(montantInBanner('0,00'), findsOneWidget);

    final awa = (await helper.getInscritsByFormation(id)).single;
    expect(awa.aPaye, isFalse);
  });

  testWidgets("refus d'inscription quand la formation est complète", (
    tester,
  ) async {
    final id = await seedFormation(places: 1);
    await seedInscrit(id);

    await tester.pumpWidget(const InscriptionFormationApp());
    await pumpUntil(tester, find.text('Flutter'));
    await openInscrits(tester);

    await tester.tap(find.text('Inscrit'));
    await finishTransition(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'Bilal');
    await tester.enterText(find.byType(TextFormField).at(1), '0607080910');
    await tester.tap(find.text('Inscrire'));
    await pumpUntil(tester, find.text('Formation complète'));

    // Aucun inscrit supplémentaire n'a été enregistré.
    expect(await helper.countInscritsByFormation(id), 1);
  });
}
