import 'package:devmobile_inscription_a_une_formation/main.dart';
import 'package:material_ui/material_ui.dart';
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

  testWidgets('le formulaire de formation valide les champs', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const InscriptionFormationApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Nouvelle formation'), findsOneWidget);

    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();
    expect(find.text("L'intitulé est obligatoire."), findsOneWidget);
    expect(find.text('Choisis une date de début.'), findsOneWidget);
    expect(find.text('Prix numérique positif requis.'), findsOneWidget);
    expect(find.text('Nombre de places entier > 0 requis.'), findsOneWidget);
  });
}
