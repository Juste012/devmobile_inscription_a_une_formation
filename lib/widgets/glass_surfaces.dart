import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Palette officielle du projet.
abstract final class AppColors {
  static const Color primary = Color(0xFF1E3A8A);
  static const Color secondary = Color(0xFF6284C7);
  static const Color background = Color(0xFFF8FAFC);
  static const Color card = Color(0xFFFFFFFF);

  static const Color success = Color(0xFF16A34A);
  static const Color successSurface = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFD97706);
  static const Color warningSurface = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSurface = Color(0xFFFEE2E2);
}

/// Jetons de géométrie du design « verre » (glassmorphism).
abstract final class GlassTokens {
  static const double blur = 22;
  static const double radiusSmall = 12;
  static const double radiusMedium = 18;
  static const double radiusLarge = 26;
  static const double radiusPill = 999;
}

/// Fond dégradé avec halos colorés, sur lesquels le verre peut flouter.
class AuroraBackground extends StatelessWidget {
  const AuroraBackground({super.key, required this.child});

  final Widget child;

  static const List<Color> _lightBase = [
    AppColors.background,
    Color(0xFFEEF2FF),
    Color(0xFFE8EDFB),
  ];
  static const List<Color> _darkBase = [
    Color(0xFF0B1220),
    Color(0xFF111827),
    Color(0xFF1E1B4B),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? _darkBase : _lightBase;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Fond statique isolé : le contenu qui défile ne le repeint plus.
        RepaintBoundary(
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: base,
                  ),
                ),
              ),
              Positioned(
                top: -110,
                left: -80,
                child: _Halo(
                  color: AppColors.primary,
                  size: 320,
                  opacity: isDark ? 0.35 : 0.18,
                ),
              ),
              Positioned(
                top: 160,
                right: -120,
                child: _Halo(
                  color: AppColors.secondary,
                  size: 360,
                  opacity: isDark ? 0.30 : 0.28,
                ),
              ),
              Positioned(
                bottom: -140,
                left: 40,
                child: _Halo(
                  color: AppColors.secondary,
                  size: 340,
                  opacity: isDark ? 0.22 : 0.20,
                ),
              ),
            ],
          ),
        ),
        child,
      ],
    );
  }
}

class _Halo extends StatelessWidget {
  const _Halo({required this.color, required this.size, required this.opacity});

  final Color color;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

/// Écran complet avec le fond « aurore » et une barre d'application en verre.
///
/// Sert de base commune aux écrans du module 4 et de l'assemblage : le fond
/// translucide laisse voir les halos derrière les surfaces en verre.
class GlassScaffold extends StatelessWidget {
  const GlassScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.floatingActionButton,
    this.bottomNavigationBar,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) {
    return AuroraBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        appBar: appBar,
        body: body,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: bottomNavigationBar,
      ),
    );
  }
}

/// Surface en verre dépoli : flou de l'arrière-plan, teinte translucide,
/// bord lumineux et ombre douce.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.margin,
    this.borderRadius = GlassTokens.radiusLarge,
    this.blur = GlassTokens.blur,
    this.tint,
    this.width,
    this.height,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blur;
  final Color? tint;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseTint = tint ?? Colors.white;
    final radius = BorderRadius.circular(borderRadius);

    final surface = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            baseTint.withValues(alpha: isDark ? 0.14 : 0.62),
            baseTint.withValues(alpha: isDark ? 0.06 : 0.34),
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: isDark ? 0.22 : 0.80),
        ),
      ),
      child: child,
    );

    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        // Un flou nul signifie « verre plat » : on évite le BackdropFilter,
        // très coûteux en rasterisation, dans les listes qui défilent.
        child: blur <= 0
            ? surface
            : BackdropFilter(
                filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: surface,
              ),
      ),
    );
  }
}
