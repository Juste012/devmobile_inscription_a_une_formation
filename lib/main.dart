import 'package:flutter/material.dart';

import 'widgets/common_widgets.dart';

void main() {
  runApp(const InscriptionFormationApp());
}

class InscriptionFormationApp extends StatelessWidget {
  const InscriptionFormationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inscriptions Formation',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      initialRoute: HomePage.routeName,
      routes: {HomePage.routeName: (_) => const HomePage()},
    );
  }
}

/// Thème commun de l'application, construit sur la palette du projet.
ThemeData buildAppTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: brightness,
      ).copyWith(
        primary: isDark ? AppColors.secondary : AppColors.primary,
        secondary: AppColors.secondary,
        error: AppColors.danger,
      );
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(GlassTokens.radiusMedium),
    borderSide: BorderSide(color: AppColors.secondary.withValues(alpha: 0.45)),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: isDark
        ? const Color(0xFF0B1220)
        : AppColors.background,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      foregroundColor: isDark ? Colors.white : AppColors.primary,
      titleTextStyle: TextStyle(
        color: isDark ? Colors.white : AppColors.primary,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: isDark ? 0.08 : 0.65),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

/// Coquille de navigation principale.
///
/// Les écrans des modules 2 et 3 remplaceront progressivement les
/// emplacements ; l'onglet Démo présente le design system du module 4.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static const String routeName = '/';

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  static const List<NavigationDestination> _destinations = [
    NavigationDestination(
      icon: Icon(Icons.school_outlined),
      selectedIcon: Icon(Icons.school),
      label: 'Formations',
    ),
    NavigationDestination(
      icon: Icon(Icons.people_outline),
      selectedIcon: Icon(Icons.people),
      label: 'Inscrits',
    ),
    NavigationDestination(
      icon: Icon(Icons.palette_outlined),
      selectedIcon: Icon(Icons.palette),
      label: 'Démo',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AuroraBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        appBar: AppBar(title: const Text('Inscriptions Formation')),
        body: SafeArea(
          bottom: false,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: switch (_index) {
              1 => const _InscritsTab(key: ValueKey(1)),
              2 => const _DemoTab(key: ValueKey(2)),
              _ => const _FormationsTab(key: ValueKey(0)),
            },
          ),
        ),
        bottomNavigationBar: GlassNavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (index) => setState(() => _index = index),
          destinations: _destinations,
        ),
      ),
    );
  }
}

class _FormationsTab extends StatelessWidget {
  const _FormationsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
      children: const [
        GlassEmptyState(
          icon: Icons.school_outlined,
          title: 'Gestion des formations',
          message: 'Écran du module 2 (lib/screens/formations_list_screen.dart) à brancher ici.',
        ),
      ],
    );
  }
}

class _InscritsTab extends StatelessWidget {
  const _InscritsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
      children: const [
        GlassEmptyState(
          icon: Icons.people_outline,
          title: 'Gestion des inscrits',
          message: 'Écran du module 3 (lib/screens/inscrits_list_screen.dart) à brancher ici.',
        ),
      ],
    );
  }
}

class _DemoTab extends StatelessWidget {
  const _DemoTab({super.key});

  void _demoAction(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Démo : action à brancher sur un écran réel.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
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
    );
  }
}
