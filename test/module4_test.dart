import 'package:devmobile_inscription_a_une_formation/models/formation.dart';
import 'package:devmobile_inscription_a_une_formation/services/formation_business_service.dart';
import 'package:devmobile_inscription_a_une_formation/widgets/common_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Formation _formation({int places = 10, double prix = 25000}) {
  return Formation(
    intitule: 'Flutter',
    dateDebut: '2026-01-15',
    prix: prix,
    places: places,
  );
}

void main() {
  group('FormationStats', () {
    test('places restantes = places - inscrits', () {
      final stats = FormationStats(
        formation: _formation(places: 10),
        inscrits: 4,
        payes: 2,
      );
      expect(stats.placesRestantes, 6);
      expect(stats.complete, isFalse);
    });

    test('places restantes jamais négatives', () {
      final stats = FormationStats(
        formation: _formation(places: 3),
        inscrits: 5,
        payes: 0,
      );
      expect(stats.placesRestantes, 0);
      expect(stats.complete, isTrue);
    });

    test('montant encaissé = inscrits payés x prix', () {
      final stats = FormationStats(
        formation: _formation(prix: 1000),
        inscrits: 5,
        payes: 2,
      );
      expect(stats.montantEncaisse, 2000);
    });

    test('taux de paiement borné', () {
      expect(
        FormationStats(
          formation: _formation(),
          inscrits: 0,
          payes: 0,
        ).tauxPaiement,
        0,
      );
      expect(
        FormationStats(
          formation: _formation(),
          inscrits: 4,
          payes: 1,
        ).tauxPaiement,
        0.25,
      );
    });
  });

  group('InscriptionRules', () {
    test('refuse quand la formation est complète', () {
      final formation = _formation(places: 3);
      expect(
        InscriptionRules.peutInscrire(formation: formation, inscritsActuels: 3),
        isFalse,
      );
      expect(
        InscriptionRules.peutInscrire(formation: formation, inscritsActuels: 2),
        isTrue,
      );
    });

    test('valide le nom et le téléphone', () {
      expect(
        InscriptionRules.validerInscrit(nom: '  ', telephone: '0102030405'),
        isNotNull,
      );
      expect(
        InscriptionRules.validerInscrit(nom: 'Awa', telephone: 'abc'),
        isNotNull,
      );
      expect(
        InscriptionRules.validerInscrit(
          nom: 'Awa',
          telephone: '+225 01 02 03 04',
        ),
        isNull,
      );
    });
  });

  group('formatMontant', () {
    test('format français avec milliers et centimes', () {
      expect(formatMontant(325000), '325 000,00');
      expect(formatMontant(1250.5), '1 250,50');
      expect(formatMontant(0), '0,00');
      expect(formatMontant(-42.1), '-42,10');
    });
  });

  group('badges', () {
    Future<void> pump(WidgetTester tester, Widget child) {
      return tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: child)),
        ),
      );
    }

    testWidgets('PlacesBadge : complet', (tester) async {
      await pump(tester, const PlacesBadge(placesRestantes: 0));
      expect(find.text('Complet'), findsOneWidget);
    });

    testWidgets('PlacesBadge : places limitées', (tester) async {
      await pump(tester, const PlacesBadge(placesRestantes: 2));
      expect(find.text('2 places restantes'), findsOneWidget);
    });

    testWidgets('PlacesBadge : disponible', (tester) async {
      await pump(tester, const PlacesBadge(placesRestantes: 12));
      expect(find.text('12 places restantes'), findsOneWidget);
    });

    testWidgets('PaiementBadge : impayé', (tester) async {
      await pump(tester, const PaiementBadge(aPaye: false));
      expect(find.text('Impayé'), findsOneWidget);
    });
  });
}
