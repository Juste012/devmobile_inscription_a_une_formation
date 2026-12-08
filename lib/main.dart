import 'package:flutter/material.dart';

import 'screens/formations_list_screen.dart';
import 'widgets/common_widgets.dart';
import 'widgets/design_system_demo.dart';

void main() {
  runApp(const InscriptionFormationApp());
}

/// Point d'entrée du module 4 : thème global et routes de l'application.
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
      initialRoute: FormationsListScreen.routeName,
      routes: {
        FormationsListScreen.routeName: (_) => const FormationsListScreen(),
        DesignSystemDemoPage.routeName: (_) => const DesignSystemDemoPage(),
      },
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
