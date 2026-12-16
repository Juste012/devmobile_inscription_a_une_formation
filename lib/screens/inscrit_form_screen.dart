import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../models/formation.dart';
import '../models/inscrit.dart';
import '../services/formation_business_service.dart';
import '../widgets/common_widgets.dart';

/// Formulaire réutilisable d'ajout ou de modification d'un inscrit.
///
/// Avant d'ajouter un inscrit, la règle métier du module 4
/// ([FormationBusinessService.peutInscrire]) est vérifiée : si la formation
/// est complète, l'inscription est refusée avec un message clair.
class InscritFormScreen extends StatefulWidget {
  const InscritFormScreen({super.key, required this.formation, this.inscrit});

  final Formation formation;
  final Inscrit? inscrit;

  bool get isEditing => inscrit != null;

  @override
  State<InscritFormScreen> createState() => _InscritFormScreenState();
}

class _InscritFormScreenState extends State<InscritFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FormationBusinessService _service = FormationBusinessService();

  late final TextEditingController _nom;
  late final TextEditingController _telephone;
  bool _aPaye = false;

  @override
  void initState() {
    super.initState();
    final inscrit = widget.inscrit;
    _nom = TextEditingController(text: inscrit?.nom ?? '');
    _telephone = TextEditingController(text: inscrit?.telephone ?? '');
    _aPaye = inscrit?.aPaye ?? false;
  }

  @override
  void dispose() {
    _nom.dispose();
    _telephone.dispose();
    super.dispose();
  }

  Future<void> _afficherComplet() {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Formation complète'),
        content: Text(
          '« ${widget.formation.intitule} » n’a plus de place disponible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final erreur = InscriptionRules.validerInscrit(
      nom: _nom.text,
      telephone: _telephone.text,
    );
    if (erreur != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(erreur)));
      return;
    }

    final idFormation = widget.formation.idFormation!;
    if (!widget.isEditing) {
      try {
        if (!await _service.peutInscrire(idFormation)) {
          if (!mounted) return;
          await _afficherComplet();
          return;
        }
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Vérification impossible : $error')),
        );
        return;
      }
    }

    final inscrit = Inscrit(
      idInscrit: widget.inscrit?.idInscrit,
      nom: _nom.text.trim(),
      telephone: _telephone.text.trim(),
      aPaye: _aPaye,
      idFormation: idFormation,
    );

    try {
      if (widget.isEditing) {
        await DatabaseHelper.instance.updateInscrit(inscrit);
      } else {
        await DatabaseHelper.instance.insertInscrit(inscrit);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Enregistrement impossible : $error')),
      );
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? "Modifier l'inscrit" : 'Nouvel inscrit'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: [
            GlassContainer(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.school_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.formation.intitule,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassContainer(
              child: Column(
                children: [
                  TextFormField(
                    controller: _nom,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nom',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) => (value ?? '').trim().isEmpty
                        ? 'Le nom est obligatoire.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _telephone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Téléphone',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (value) => (value ?? '').trim().isEmpty
                        ? 'Le téléphone est obligatoire.'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('A payé'),
                    subtitle: const Text(
                      'Le statut du paiement de cet inscrit.',
                    ),
                    value: _aPaye,
                    onChanged: (value) => setState(() => _aPaye = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: GlassPillButton(
                label: widget.isEditing ? 'Enregistrer' : 'Inscrire',
                icon: Icons.check,
                filled: true,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
