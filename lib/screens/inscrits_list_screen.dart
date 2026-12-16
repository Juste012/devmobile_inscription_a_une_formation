import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../models/formation.dart';
import '../models/inscrit.dart';
import '../services/formation_business_service.dart';
import '../widgets/common_widgets.dart';
import 'inscrit_form_screen.dart';

/// Inscrits d'une formation : bandeau récapitulatif, suivi des paiements,
/// modification et suppression.
class InscritsListScreen extends StatefulWidget {
  const InscritsListScreen({super.key, required this.formation});

  final Formation formation;

  @override
  State<InscritsListScreen> createState() => _InscritsListScreenState();
}

class _InscritsListScreenState extends State<InscritsListScreen> {
  static const EdgeInsets _listPadding = EdgeInsets.fromLTRB(20, 8, 20, 120);

  final FormationBusinessService _service = FormationBusinessService();

  late Future<FormationStats> _stats;
  late Future<List<Inscrit>> _inscrits;

  /// La formation vient toujours de la base : son identifiant y est non nul.
  int get _idFormation => widget.formation.idFormation!;

  @override
  void initState() {
    super.initState();
    _stats = _service.statsForFormation(_idFormation);
    _inscrits = DatabaseHelper.instance.getInscritsByFormation(_idFormation);
  }

  void _reload() {
    setState(() {
      _stats = _service.statsForFormation(_idFormation);
      _inscrits = DatabaseHelper.instance.getInscritsByFormation(_idFormation);
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openForm({Inscrit? inscrit}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            InscritFormScreen(formation: widget.formation, inscrit: inscrit),
      ),
    );
    if (!mounted) return;
    if (saved ?? false) _reload();
  }

  Future<void> _togglePaiement(Inscrit inscrit, bool aPaye) async {
    try {
      await DatabaseHelper.instance.updateInscrit(
        inscrit.copyWith(aPaye: aPaye),
      );
    } catch (error) {
      if (!mounted) return;
      _showError('Mise à jour impossible : $error');
      return;
    }
    if (mounted) _reload();
  }

  Future<void> _confirmDelete(Inscrit inscrit) async {
    final id = inscrit.idInscrit;
    if (id == null) return;
    final confirme = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Supprimer l'inscrit ?"),
        content: Text('« ${inscrit.nom} » sera retiré de la formation.'),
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
      await DatabaseHelper.instance.deleteInscrit(id);
    } catch (error) {
      if (!mounted) return;
      _showError('Suppression impossible : $error');
      return;
    }
    if (!mounted) return;
    _showError('Inscrit supprimé.');
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(title: Text(widget.formation.intitule)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Inscrit'),
      ),
      body: ListView(
        padding: _listPadding,
        children: [
          FutureBuilder<FormationStats>(
            future: _stats,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const SizedBox(
                  height: 120,
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return GlassContainer(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Résumé financier indisponible : ${snapshot.error}',
                  ),
                );
              }
              final stats = snapshot.data!;
              return ResumeFinancierBanner(
                intitule: stats.formation.intitule,
                placesTotales: stats.formation.places,
                placesRestantes: stats.placesRestantes,
                montantEncaisse: stats.montantEncaisse,
              );
            },
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<Inscrit>>(
            future: _inscrits,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return GlassEmptyState(
                  icon: Icons.storage_outlined,
                  title: 'Base de données indisponible',
                  message: '${snapshot.error}',
                  action: GlassPillButton(
                    label: 'Réessayer',
                    icon: Icons.refresh,
                    onPressed: _reload,
                  ),
                );
              }
              final inscrits = snapshot.data ?? const <Inscrit>[];
              if (inscrits.isEmpty) {
                return const GlassEmptyState(
                  icon: Icons.people_outline,
                  title: 'Aucun inscrit',
                  message: 'Ajoute le premier inscrit à cette formation.',
                );
              }
              return Column(
                children: [
                  for (final inscrit in inscrits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _InscritCard(
                        inscrit: inscrit,
                        onPaiementChanged: (aPaye) =>
                            _togglePaiement(inscrit, aPaye),
                        onEdit: () => _openForm(inscrit: inscrit),
                        onDelete: () => _confirmDelete(inscrit),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _InscritCard extends StatelessWidget {
  const _InscritCard({
    required this.inscrit,
    required this.onPaiementChanged,
    required this.onEdit,
    required this.onDelete,
  });

  final Inscrit inscrit;
  final ValueChanged<bool> onPaiementChanged;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initiale = inscrit.nom.trim().isEmpty
        ? '?'
        : inscrit.nom.trim()[0].toUpperCase();
    return GlassContainer(
      blur: 0,
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.14),
            child: Text(initiale),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  inscrit.nom,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(inscrit.telephone, style: theme.textTheme.bodySmall),
                const SizedBox(height: 6),
                PaiementBadge(aPaye: inscrit.aPaye),
              ],
            ),
          ),
          Checkbox(
            value: inscrit.aPaye,
            onChanged: (value) => onPaiementChanged(value ?? false),
          ),
          IconButton(
            tooltip: 'Modifier',
            visualDensity: VisualDensity.compact,
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Supprimer',
            visualDensity: VisualDensity.compact,
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, color: AppColors.danger),
          ),
        ],
      ),
    );
  }
}
