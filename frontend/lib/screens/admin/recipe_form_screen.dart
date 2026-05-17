// lib/screens/admin/recipe_form_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/colors.dart';
import '../../services/admin_recette_service.dart';
import '../../services/ingredient_service.dart';
import '../../models/ingredient.dart';

class RecipeFormScreen extends StatefulWidget {
  const RecipeFormScreen({super.key});

  @override
  State<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends State<RecipeFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Champs de base
  final _nomCtrl          = TextEditingController();
  final _descCtrl         = TextEditingController();
  final _tempsPrepCtrl    = TextEditingController();
  final _tempsCuissonCtrl = TextEditingController();
  final _origineCtrl      = TextEditingController();

  String _difficulte = 'Facile';
  static const List<String> _niveaux = ['Facile', 'Moyen', 'Difficile'];

  // Instructions
  final List<TextEditingController> _instructionCtrls = [TextEditingController()];

  // Ingrédients
  List<Ingredient> _allIngredients = [];
  final List<Map<String, dynamic>> _selectedIngredients = [];
  // [{ingredient: Ingredient, quantite: String}]

  // Image
  File? _imageFile;
  final _picker = ImagePicker();

  // État
  bool _isLoading    = false;
  bool _showPreview  = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadIngredients();
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _descCtrl.dispose();
    _tempsPrepCtrl.dispose();
    _tempsCuissonCtrl.dispose();
    _origineCtrl.dispose();
    for (var c in _instructionCtrls) c.dispose();
    super.dispose();
  }

  Future<void> _loadIngredients() async {
    try {
      final list = await IngredientService().fetchIngredients();
      setState(() => _allIngredients = list);
    } catch (_) {}
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (picked != null) setState(() => _imageFile = File(picked.path));
  }

  void _addInstruction() {
    setState(() => _instructionCtrls.add(TextEditingController()));
  }

  void _removeInstruction(int index) {
    if (_instructionCtrls.length > 1) {
      setState(() {
        _instructionCtrls[index].dispose();
        _instructionCtrls.removeAt(index);
      });
    }
  }

  void _showAddIngredientDialog() {
    Ingredient? selectedIngredient;
    final qCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Ajouter un ingrédient',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<Ingredient>(
                decoration: _inputDeco('Ingrédient'),
                items: _allIngredients
                    .where((i) => !_selectedIngredients
                    .any((s) => s['ingredient'].id == i.id))
                    .map((i) => DropdownMenuItem(value: i, child: Text(i.nom)))
                    .toList(),
                onChanged: (v) => setS(() => selectedIngredient = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: qCtrl,
                decoration: _inputDeco('Quantité (ex: 200g, 2 c.à.s)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: ZWColors.orange, foregroundColor: Colors.white),
              onPressed: () {
                if (selectedIngredient != null && qCtrl.text.trim().isNotEmpty) {
                  setState(() => _selectedIngredients.add({
                    'ingredient': selectedIngredient!,
                    'quantite':   qCtrl.text.trim(),
                  }));
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }

  // SCRUM-144 : validation complète avant soumission
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedIngredients.isEmpty) {
      setState(() => _error = 'Ajoutez au moins un ingrédient');
      return;
    }

    final instructions = _instructionCtrls
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (instructions.isEmpty) {
      setState(() => _error = 'Ajoutez au moins une étape de préparation');
      return;
    }

    setState(() { _isLoading = true; _error = null; });

    try {
      await AdminRecetteService().createRecette(
        nom:              _nomCtrl.text.trim(),
        description:      _descCtrl.text.trim(),
        niveauDifficulte: _difficulte,
        tempsPreparation: int.parse(_tempsPrepCtrl.text.trim()),
        tempsCuisson:     _tempsCuissonCtrl.text.trim().isEmpty
            ? null
            : int.parse(_tempsCuissonCtrl.text.trim()),
        origineCulinaires: _origineCtrl.text.trim().isEmpty ? null : _origineCtrl.text.trim(),
        instructions:      instructions,
        ingredients:       _selectedIngredients
            .map((s) => {
          'id':      s['ingredient'].id,
          'quantite': s['quantite'],
        })
            .toList(),
        image: _imageFile,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Recette publiée avec succès !'),
            backgroundColor: Color(0xFF4CAF50),
          ),
        );
        Navigator.pop(context, true); // retourne true pour rafraîchir la liste
      }
    } catch (e) {
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZWColors.fondPrincipal,
      appBar: AppBar(
        backgroundColor: ZWColors.fondPrincipal,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: ZWColors.brunFonce),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Nouvelle recette',
          style: TextStyle(
            color: ZWColors.brunFonce,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        actions: [
          // SCRUM-144 : bouton aperçu
          TextButton.icon(
            onPressed: () => setState(() => _showPreview = !_showPreview),
            icon: Icon(
              _showPreview ? Icons.edit_rounded : Icons.visibility_rounded,
              size: 18, color: ZWColors.orange,
            ),
            label: Text(
              _showPreview ? 'Éditer' : 'Aperçu',
              style: const TextStyle(color: ZWColors.orange, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: _showPreview ? _buildPreview() : _buildForm(),
      bottomNavigationBar: _showPreview ? null : _buildSubmitBar(),
    );
  }

  // ── Formulaire ──────────────────────────────────────────────────────────────

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Image
          _buildImagePicker(),
          const SizedBox(height: 20),

          // Nom
          _buildSection('Informations générales'),
          _field(_nomCtrl, 'Nom de la recette *',
              validator: (v) => v!.trim().isEmpty ? 'Champ requis' : null),
          const SizedBox(height: 12),
          _field(_descCtrl, 'Description', maxLines: 3),
          const SizedBox(height: 12),

          // Difficulté
          _buildDifficulteSelector(),
          const SizedBox(height: 12),

          // Temps
          Row(children: [
            Expanded(
              child: _field(_tempsPrepCtrl, 'Temps prépa (min) *',
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v!.trim().isEmpty) return 'Requis';
                    if (int.tryParse(v.trim()) == null) return 'Nombre entier';
                    return null;
                  }),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _field(_tempsCuissonCtrl, 'Temps cuisson (min)',
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v!.trim().isNotEmpty && int.tryParse(v.trim()) == null) {
                      return 'Nombre entier';
                    }
                    return null;
                  }),
            ),
          ]),
          const SizedBox(height: 12),
          _field(_origineCtrl, 'Origine culinaire (ex: Maroc)'),
          const SizedBox(height: 24),

          // Ingrédients
          _buildSection('Ingrédients'),
          ..._selectedIngredients.asMap().entries.map((e) =>
              _ingredientRow(e.key, e.value)),
          const SizedBox(height: 10),
          _addButton('Ajouter un ingrédient', Icons.add_rounded, _showAddIngredientDialog),
          const SizedBox(height: 24),

          // Instructions
          _buildSection('Étapes de préparation'),
          ..._instructionCtrls.asMap().entries.map((e) =>
              _instructionRow(e.key, e.value)),
          const SizedBox(height: 10),
          _addButton('Ajouter une étape', Icons.add_rounded, _addInstruction),

          if (_error != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: Text(_error!,
                  style: const TextStyle(color: Colors.red, fontSize: 13)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: _imageFile != null ? null : ZWColors.beigeInput,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: ZWColors.orange.withOpacity(0.3),
              width: 1.5,
              strokeAlign: BorderSide.strokeAlignInside),
          image: _imageFile != null
              ? DecorationImage(
              image: FileImage(_imageFile!), fit: BoxFit.cover)
              : null,
        ),
        child: _imageFile == null
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate_rounded,
                size: 40, color: ZWColors.orange.withOpacity(0.7)),
            const SizedBox(height: 8),
            const Text('Ajouter une photo',
                style: TextStyle(color: ZWColors.taupe, fontSize: 13)),
          ],
        )
            : Align(
          alignment: Alignment.bottomRight,
          child: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.edit_rounded,
                color: Colors.white, size: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildDifficulteSelector() {
    return Row(
      children: _niveaux.map((n) {
        final active = _difficulte == n;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _difficulte = n),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(
                right: n != _niveaux.last ? 8 : 0,
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: active ? ZWColors.orange : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: active ? ZWColors.orange : ZWColors.beigeInput,
                ),
              ),
              child: Center(
                child: Text(n,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white : ZWColors.taupe,
                    )),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _ingredientRow(int index, Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ZWColors.beigeInput),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded,
              size: 18, color: ZWColors.vertBasilic),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${data['ingredient'].nom}  •  ${data['quantite']}',
              style: const TextStyle(fontSize: 13, color: ZWColors.brunFonce),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _selectedIngredients.removeAt(index)),
            child: const Icon(Icons.close_rounded, size: 18, color: ZWColors.taupe),
          ),
        ],
      ),
    );
  }

  Widget _instructionRow(int index, TextEditingController ctrl) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            margin: const EdgeInsets.only(top: 12, right: 10),
            decoration: const BoxDecoration(
                color: ZWColors.orange, shape: BoxShape.circle),
            child: Center(
              child: Text('${index + 1}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
            ),
          ),
          Expanded(
            child: TextFormField(
              controller: ctrl,
              maxLines: 2,
              decoration: _inputDeco('Étape ${index + 1}'),
              style: const TextStyle(fontSize: 13, color: ZWColors.brunFonce),
            ),
          ),
          if (_instructionCtrls.length > 1)
            GestureDetector(
              onTap: () => _removeInstruction(index),
              child: Container(
                margin: const EdgeInsets.only(top: 12, left: 8),
                child: const Icon(Icons.close_rounded,
                    size: 18, color: ZWColors.taupe),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSection(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(title,
        style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: ZWColors.brunFonce)),
  );

  Widget _addButton(String label, IconData icon, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: ZWColors.orangeLight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: ZWColors.orange.withOpacity(0.3),
                style: BorderStyle.solid),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: ZWColors.orange),
              const SizedBox(width: 6),
              Text(label,
                  style: const TextStyle(
                      color: ZWColors.orange,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );

  Widget _field(
      TextEditingController ctrl,
      String hint, {
        int maxLines = 1,
        TextInputType keyboardType = TextInputType.text,
        String? Function(String?)? validator,
      }) =>
      TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        style: const TextStyle(fontSize: 14, color: ZWColors.brunFonce),
        decoration: _inputDeco(hint),
      );

  InputDecoration _inputDeco(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: ZWColors.taupe, fontSize: 13),
    filled: true,
    fillColor: Colors.white,
    contentPadding:
    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: ZWColors.beigeInput),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: ZWColors.beigeInput),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: ZWColors.orange, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Colors.red),
    ),
  );

  // ── Bouton de soumission ────────────────────────────────────────────────────

  Widget _buildSubmitBar() => Container(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
    color: ZWColors.fondPrincipal,
    child: SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : _submit,
        icon: _isLoading
            ? const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
              color: Colors.white, strokeWidth: 2),
        )
            : const Icon(Icons.publish_rounded, size: 20),
        label: Text(
          _isLoading ? 'Publication...' : 'Publier la recette',
          style: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w700),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: ZWColors.orange,
          foregroundColor: Colors.white,
          disabledBackgroundColor: ZWColors.orange.withOpacity(0.5),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
      ),
    ),
  );

  // ── SCRUM-144 : Aperçu avant publication ───────────────────────────────────

  Widget _buildPreview() {
    final instructions = _instructionCtrls
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Image preview
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: _imageFile != null
                ? Image.file(_imageFile!, fit: BoxFit.cover)
                : Container(
              color: ZWColors.orangeLight,
              child: const Center(
                child: Icon(Icons.restaurant_rounded,
                    color: ZWColors.orange, size: 60),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Nom
        Text(
          _nomCtrl.text.trim().isEmpty ? 'Nom de la recette' : _nomCtrl.text.trim(),
          style: const TextStyle(
              fontSize: 22, fontWeight: FontWeight.w800, color: ZWColors.brunFonce),
        ),
        const SizedBox(height: 6),

        // Méta
        Row(children: [
          const Icon(Icons.access_time_rounded, size: 14, color: ZWColors.orange),
          const SizedBox(width: 4),
          Text(
            _tempsPrepCtrl.text.isEmpty ? '-- min' : '${_tempsPrepCtrl.text} min',
            style: const TextStyle(fontSize: 13, color: ZWColors.taupe),
          ),
          const SizedBox(width: 14),
          const Icon(Icons.bar_chart_rounded, size: 14, color: ZWColors.taupe),
          const SizedBox(width: 4),
          Text(_difficulte,
              style: const TextStyle(fontSize: 13, color: ZWColors.taupe)),
        ]),
        const SizedBox(height: 12),

        if (_descCtrl.text.isNotEmpty) ...[
          Text(_descCtrl.text,
              style: const TextStyle(
                  fontSize: 13, color: ZWColors.taupe, height: 1.5)),
          const SizedBox(height: 16),
        ],

        // Ingrédients
        if (_selectedIngredients.isNotEmpty) ...[
          const Text('Ingrédients',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ZWColors.brunFonce)),
          const SizedBox(height: 8),
          ..._selectedIngredients.map((s) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              const Icon(Icons.check_circle_rounded,
                  size: 16, color: ZWColors.vertBasilic),
              const SizedBox(width: 8),
              Expanded(
                child: Text(s['ingredient'].nom,
                    style: const TextStyle(
                        fontSize: 13, color: ZWColors.brunFonce)),
              ),
              Text(s['quantite'],
                  style: const TextStyle(
                      fontSize: 13, color: ZWColors.taupe)),
            ]),
          )),
          const SizedBox(height: 16),
        ],

        // Instructions
        if (instructions.isNotEmpty) ...[
          const Text('Préparation',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ZWColors.brunFonce)),
          const SizedBox(height: 8),
          ...instructions.asMap().entries.map((e) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: e.key == 0
                  ? Border.all(
                  color: ZWColors.orange.withOpacity(0.5), width: 1.5)
                  : null,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: e.key == 0 ? ZWColors.orange : ZWColors.beigeInput,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text('${e.key + 1}',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: e.key == 0
                                ? Colors.white
                                : ZWColors.taupe)),
                  ),
                ),
                Expanded(
                  child: Text(e.value,
                      style: const TextStyle(
                          fontSize: 13,
                          color: ZWColors.brunFonce,
                          height: 1.5)),
                ),
              ],
            ),
          )),
        ],

        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : _submit,
            icon: const Icon(Icons.publish_rounded, size: 20),
            label: const Text('Confirmer et publier',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            style: ElevatedButton.styleFrom(
              backgroundColor: ZWColors.orange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }
}