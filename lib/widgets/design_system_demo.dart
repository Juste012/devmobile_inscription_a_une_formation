import 'package:flutter/material.dart';

import 'common_widgets.dart';

/// Vitrine des composants partagés du module 4.
///
/// Accessible depuis l'icône palette de l'écran d'accueil. Les valeurs
/// affichées sont des exemples : ce ne sont jamais des données de la base.
class DesignSystemDemoPage extends StatelessWidget {
  const DesignSystemDemoPage({super.key});

  static const String routeName = '/demo';

  void _demoAction(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Démo : action à brancher sur un écran réel.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(title: const Text('Design system')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          const GlassContainer(
            padding: EdgeInsets.all(16),
            child: Text(
              'Vitrine des composants partagés du module 4. '
              'Les valeurs affichées sont des exemples, pas des données de la base.',
            ),
          ),
          const GlassSectionTitle('Badges de statut (exemple)'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: const [
              PlacesBadge(placesRestantes: 12),
              PlacesBadge(placesRestantes: 2),
              PlacesBadge(placesRestantes: 0),
              PaiementBadge(aPaye: true),
              PaiementBadge(aPaye: false),
            ],
          ),
          const SizedBox(height: 8),
          const GlassSectionTitle('Résumé financier (exemple)'),
          const ResumeFinancierBanner(
            intitule: 'Développement mobile Flutter',
            placesTotales: 20,
            placesRestantes: 7,
            montantEncaisse: 325000,
          ),
          const GlassSectionTitle('Statistiques (exemple)'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Expanded(
                child: GlassStatTile(
                  label: 'Formations',
                  value: '4',
                  icon: Icons.school_outlined,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: GlassStatTile(
                  label: 'Inscrits',
                  value: '37',
                  icon: Icons.people_outline,
                  accent: AppColors.secondary,
                ),
              ),
            ],
          ),
          const GlassSectionTitle('Actions (exemple)'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GlassPillButton(
                label: 'Nouvelle formation',
                icon: Icons.add,
                filled: true,
                onPressed: () => _demoAction(context),
              ),
              GlassPillButton(
                label: 'Filtrer',
                icon: Icons.filter_list,
                onPressed: () => _demoAction(context),
              ),
              GlassIconButton(
                icon: Icons.refresh,
                tooltip: 'Rafraîchir',
                onPressed: () => _demoAction(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
