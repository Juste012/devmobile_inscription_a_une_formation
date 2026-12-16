import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../models/formation.dart';
import '../widgets/common_widgets.dart';

/// Formulaire réutilisable d'ajout ou de modification d'une formation.
///
/// En mode modification, la [formation] existante est passée en paramètre et
/// pré-remplit les champs.
class FormationFormScreen extends StatefulWidget {
  const FormationFormScreen({super.key, this.formation});

  final Formation? formation;

  bool get isEditing => formation != null;

  @override
  State<FormationFormScreen> createState() => _FormationFormScreenState();
}

class _FormationFormScreenState extends State<FormationFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _intitule;
  late final TextEditingController _prix;
  late final TextEditingController _places;
  late final TextEditingController _date;
  DateTime? _dateDebut;

  @override
  void initState() {
    super.initState();
    final formation = widget.formation;
    _intitule = TextEditingController(text: formation?.intitule ?? '');
    _prix = TextEditingController(
      text: formation == null ? '' : _formatPrix(formation.prix),
    );
    _places = TextEditingController(text: formation?.places.toString() ?? '');
    _dateDebut = formation == null
        ? null
        : DateTime.tryParse(formation.dateDebut);
    _date = TextEditingController(
      text: _dateDebut == null ? '' : _formatDate(_dateDebut!),
    );
  }

  @override
  void dispose() {
    _intitule.dispose();
    _prix.dispose();
    _places.dispose();
    _date.dispose();
    super.dispose();
  }

  static String _formatPrix(double prix) => prix == prix.roundToDouble()
      ? prix.toStringAsFixed(0)
      : prix.toStringAsFixed(2);

  static String _formatDate(DateTime date) {
    final mois = date.month.toString().padLeft(2, '0');
    final jour = date.day.toString().padLeft(2, '0');
    return '${date.year}-$mois-$jour';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateDebut ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (picked == null) return;
    setState(() {
      _dateDebut = picked;
      _date.text = _formatDate(picked);
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final date = _dateDebut;
    if (date == null) return;

    final formation = Formation(
      idFormation: widget.formation?.idFormation,
      intitule: _intitule.text.trim(),
      dateDebut: _formatDate(date),
      prix: double.parse(_prix.text.trim().replaceAll(',', '.')),
      places: int.parse(_places.text.trim()),
    );

    try {
      if (widget.isEditing) {
        await DatabaseHelper.instance.updateFormation(formation);
      } else {
        await DatabaseHelper.instance.insertFormation(formation);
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

  String? _validateDate(String? value) {
    return _dateDebut == null ? 'Choisis une date de début.' : null;
  }

  String? _validatePrix(String? value) {
    final prix = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
    if (prix == null || prix <= 0) return 'Prix numérique positif requis.';
    return null;
  }

  String? _validatePlaces(String? value) {
    final places = int.tryParse((value ?? '').trim());
    if (places == null || places <= 0) {
      return 'Nombre de places entier > 0 requis.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'Modifier la formation' : 'Nouvelle formation',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: [
            GlassContainer(
              child: Column(
                children: [
                  TextFormField(
                    controller: _intitule,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Intitulé',
                      prefixIcon: Icon(Icons.title),
                    ),
                    validator: (value) => (value ?? '').trim().isEmpty
                        ? "L'intitulé est obligatoire."
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _date,
                    readOnly: true,
                    onTap: _pickDate,
                    decoration: const InputDecoration(
                      labelText: 'Date de début',
                      prefixIcon: Icon(Icons.event_outlined),
                      hintText: 'Choisir une date',
                    ),
                    validator: _validateDate,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _prix,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Prix',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                    validator: _validatePrix,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _places,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nombre de places',
                      prefixIcon: Icon(Icons.groups_outlined),
                    ),
                    validator: _validatePlaces,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: GlassPillButton(
                label: widget.isEditing ? 'Enregistrer' : 'Ajouter',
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
