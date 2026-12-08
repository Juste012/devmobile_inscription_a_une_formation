import 'package:devmobile_inscription_a_une_formation/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'la coquille affiche la navigation et les emplacements des modules',
    (tester) async {
      await tester.pumpWidget(const InscriptionFormationApp());
      await tester.pumpAndSettle();

      expect(find.text('Inscriptions Formation'), findsOneWidget);
      expect(find.text('Gestion des formations'), findsOneWidget);

      await tester.tap(find.text('Inscrits'));
      await tester.pumpAndSettle();
      expect(find.text('Gestion des inscrits'), findsOneWidget);

      await tester.tap(find.text('Démo'));
      await tester.pumpAndSettle();
      expect(find.text('Badges de statut (exemple)'), findsOneWidget);
      expect(find.text('Complet'), findsOneWidget);
    },
  );
}
