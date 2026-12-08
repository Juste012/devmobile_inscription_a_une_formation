import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/formation.dart';
import '../services/formation_business_service.dart';
import '../widgets/common_widgets.dart';
import '../widgets/design_system_demo.dart';
import 'formation_form_screen.dart';
import 'inscrits_list_screen.dart';

/// Liste des formations : ajout, modification, suppression et accès aux
/// inscrits de chaque formation.
class FormationsListScreen extends StatefulWidget {
  const FormationsListScreen({super.key});

  static const String routeName = '/';

  @override
  State<FormationsListScreen> createState() => _FormationsListScreenState();
}

class _FormationsListScreenState extends State<FormationsListScreen> {
  static const EdgeInsets _listPadding = EdgeInsets.fromLTRB(20, 8, 20, 120);

  final FormationBusinessService _service = FormationBusinessService();
  late Future<List<FormationStats>> _stats = _service.allFormationStats();

  void _reload() {
    setState(() => _stats = _service.allFormationStats());
  }

  Future<void> _openForm({Formation? formation}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => FormationFormScreen(formation: formation),
      ),
    );
    if (!mounted) return;
    if (saved ?? false) _reload();
  }

  Future<void> _openInscrits(Formation formation) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => InscritsListScreen(formation: formation),
      ),
    );
    if (mounted) _reload();
  }

  Future<void> _confirmDelete(Formation formation) async {
    final id = formation.idFormation;
    if (id == null) return;
    final confirme = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer la formation ?'),
        content: Text(
          '« ${formation.intitule} » et tous ses inscrits seront supprimés.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (!(confirme ?? false)) return;
    try {
      await DatabaseHelper.instance.deleteFormation(id);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Suppression impossible : $error')),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Formation supprimée.')));
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: const Text('Formations'),
        actions: [
          IconButton(
            tooltip: 'Composants du design',
            onPressed: () =>
                Navigator.of(context).pushNamed(DesignSystemDemoPage.routeName),
            icon: const Icon(Icons.palette_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Formation'),
      ),
      body: FutureBuilder<List<FormationStats>>(
        future: _stats,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ListView(
              padding: _listPadding,
              children: [
                GlassEmptyState(
                  icon: Icons.storage_outlined,
                  title: 'Base de données indisponible',
                  message:
                      'SQLite ne fonctionne que sur mobile (Android/iOS).\n${snapshot.error}',
                  action: GlassPillButton(
                    label: 'Réessayer',
                    icon: Icons.refresh,
                    onPressed: _reload,
                  ),
                ),
              ],
            );
          }
          final stats = snapshot.data ?? const <FormationStats>[];
          if (stats.isEmpty) {
            return const Padding(
              padding: _listPadding,
              child: GlassEmptyState(
                icon: Icons.school_outlined,
                title: 'Aucune formation',
                message: 'Ajoute ta première formation avec le bouton + en bas à droite.',
              ),
            );
          }
          return ListView.separated(
            padding: _listPadding,
            itemCount: stats.length,
            separatorBuilder: (context, index) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final formationStats = stats[index];
              return _FormationCard(
                stats: formationStats,
                onTap: () => _openInscrits(formationStats.formation),
                onEdit: () => _openForm(formation: formationStats.formation),
                onDelete: () => _confirmDelete(formationStats.formation),
              );
            },
          );
        },
      ),
    );
  }
}

class _FormationCard extends StatelessWidget {
  const _FormationCard({
    required this.stats,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final FormationStats stats;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formation = stats.formation;
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    formation.intitule,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PlacesBadge(placesRestantes: stats.placesRestantes),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                _Info(icon: Icons.event_outlined, text: formation.dateDebut),
                _Info(
                  icon: Icons.payments_outlined,
                  text: formatMontant(formation.prix),
                ),
                _Info(
                  icon: Icons.people_outline,
                  text: '${stats.inscrits}/${formation.places} inscrits',
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                TextButton.icon(
                  onPressed: onTap,
                  icon: const Icon(Icons.people_alt_outlined, size: 18),
                  label: const Text('Inscrits'),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Modifier',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Supprimer',
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.danger,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: theme.colorScheme.secondary),
        const SizedBox(width: 4),
        Text(text, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
