import 'package:devmobile_inscription_a_une_formation/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('la liste des formations reste utilisable sans base locale', (
    tester,
  ) async {
    await tester.pumpWidget(const InscriptionFormationApp());
    await tester.pumpAndSettle();

    expect(find.text('Formations'), findsOneWidget);
    // sqflite n'existe pas dans les tests : l'écran doit afficher une erreur
    // claire au lieu de planter.
    expect(find.text('Base de données indisponible'), findsOneWidget);
  });

  testWidgets('la page de démonstration présente les composants du module 4', (
    tester,
  ) async {
    await tester.pumpWidget(const InscriptionFormationApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Composants du design'));
    await tester.pumpAndSettle();

    expect(find.text('Badges de statut (exemple)'), findsOneWidget);
    expect(find.text('Complet'), findsOneWidget);
    expect(find.text('Impayé'), findsOneWidget);
  });
}
