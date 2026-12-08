import 'package:flutter/material.dart';

import 'glass_surfaces.dart';

/// Montant au format français : espace pour les milliers, virgule décimale.
///
/// Exemple : `325000` -> `325 000,00`. Aucune dépendance externe.
String formatMontant(double valeur) {
  final centimesTotal = (valeur.abs() * 100).round();
  final entier = centimesTotal ~/ 100;
  final centimes = (centimesTotal % 100).toString().padLeft(2, '0');
  final milliers = entier.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ' ',
  );
  return '${valeur < 0 ? '-' : ''}$milliers,$centimes';
}

/// Badge de disponibilité des places.
///
/// - rouge « Complet » quand il n'en reste aucune ;
/// - orange quand il en reste 3 ou moins ;
/// - vert « X places restantes » sinon.
class PlacesBadge extends StatelessWidget {
  const PlacesBadge({super.key, required this.placesRestantes});

  final int placesRestantes;

  @override
  Widget build(BuildContext context) {
    final restantes = placesRestantes < 0 ? 0 : placesRestantes;
    final (
      String label,
      Color couleur,
      Color fond,
      IconData icone,
    ) = switch (restantes) {
      0 => ('Complet', AppColors.danger, AppColors.dangerSurface, Icons.block),
      <= 3 => (
        restantes == 1 ? '1 place restante' : '$restantes places restantes',
        AppColors.warning,
        AppColors.warningSurface,
        Icons.hourglass_bottom,
      ),
      _ => (
        '$restantes places restantes',
        AppColors.success,
        AppColors.successSurface,
        Icons.event_available,
      ),
    };
    return _Badge(label: label, couleur: couleur, fond: fond, icone: icone);
  }
}

/// Badge de paiement d'un inscrit : vert « Payé », rouge « Impayé ».
class PaiementBadge extends StatelessWidget {
  const PaiementBadge({super.key, required this.aPaye});

  final bool aPaye;

  @override
  Widget build(BuildContext context) {
    return aPaye
        ? const _Badge(
            label: 'Payé',
            couleur: AppColors.success,
            fond: AppColors.successSurface,
            icone: Icons.check_circle_outline,
          )
        : const _Badge(
            label: 'Impayé',
            couleur: AppColors.danger,
            fond: AppColors.dangerSurface,
            icone: Icons.error_outline,
          );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.couleur,
    required this.fond,
    required this.icone,
  });

  final String label;
  final Color couleur;
  final Color fond;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: fond,
        borderRadius: BorderRadius.circular(GlassTokens.radiusPill),
        border: Border.all(color: couleur.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 16, color: couleur),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: couleur, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// Bandeau récapitulatif d'une formation : intitulé, places et montant encaissé.
class ResumeFinancierBanner extends StatelessWidget {
  const ResumeFinancierBanner({
    super.key,
    required this.intitule,
    required this.placesTotales,
    required this.placesRestantes,
    required this.montantEncaisse,
  });

  final String intitule;
  final int placesTotales;
  final int placesRestantes;
  final double montantEncaisse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  intitule,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PlacesBadge(placesRestantes: placesRestantes),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _Metric(
                  icone: Icons.event_seat_outlined,
                  label: 'Places restantes',
                  valeur: '$placesRestantes / $placesTotales',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Metric(
                  icone: Icons.payments_outlined,
                  label: 'Montant encaissé',
                  valeur: formatMontant(montantEncaisse),
                  accent: AppColors.success,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.icone,
    required this.label,
    required this.valeur,
    this.accent,
  });

  final IconData icone;
  final String label;
  final String valeur;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleur = accent ?? theme.colorScheme.primary;
    return Row(
      children: [
        Icon(icone, size: 22, color: couleur),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                valeur,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(label, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

/// Tuile de statistique : valeur mise en avant, libellé et icône.
class GlassStatTile extends StatelessWidget {
  const GlassStatTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.accent,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = accent ?? theme.colorScheme.primary;
    return GlassContainer(
      padding: const EdgeInsets.all(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) Icon(icon, color: color),
          const SizedBox(height: 10),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
