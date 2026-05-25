// lib/screens/recettes/recette_detail_screen.dart

import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../models/recette.dart';
import '../../services/recette_service.dart';
import '../../widgets/bottom_nav_bar.dart';
import 'package:share_plus/share_plus.dart';

class RecetteDetailScreen extends StatefulWidget {
  final int recetteId;
  final int nombrePersonnesInitial;

  const RecetteDetailScreen({
    super.key,
    required this.recetteId,
    this.nombrePersonnesInitial = 4,
  });

  @override
  State<RecetteDetailScreen> createState() => _RecetteDetailScreenState();
}

class _RecetteDetailScreenState extends State<RecetteDetailScreen> {
  final _service    = RecetteService();
  final _scrollCtrl = ScrollController();

  final List<GlobalKey> _stepKeys = [];

  RecetteDetail? _detail;
  bool    _isLoading = true;
  String? _error;

  int _tab         = 0;
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  // ── Chargement ──────────────────────────────────────────────────────────────

  Future<void> _load() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final d = await _service.fetchDetail(widget.recetteId);
      _stepKeys.clear();
      for (var _ in d.instructions) {
        _stepKeys.add(GlobalKey());
      }
      setState(() { _detail = d; _isLoading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  // ── Navigation étapes ───────────────────────────────────────────────────────

  void _nextStep() {
    final d = _detail!;
    if (_currentStep < d.instructions.length - 1) {
      setState(() => _currentStep++);
      _scrollToStep(_currentStep);
    }
  }

  void _scrollToStep(int index) {
    final ctx = _stepKeys[index].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        alignment: 0.1,
      );
    }
  }

  // ── Share ───────────────────────────────────────────────────────────────────

  void _shareRecette() {
    if (_detail == null) return;
    final d = _detail!;
    Share.share(
      '🍽️ ${d.nom}\n⏱️ ${d.tempsPreparation} min • ${d.niveauDifficulte}\n\nzerowaste://recette/${d.id}',
      subject: d.nom,
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: ZWColors.fondPrincipal,
        body: Center(child: CircularProgressIndicator(color: ZWColors.orange)),
      );
    }
    if (_error != null || _detail == null) {
      return Scaffold(
        backgroundColor: ZWColors.fondPrincipal,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 48, color: ZWColors.taupe),
              const SizedBox(height: 12),
              const Text('Impossible de charger la recette'),
              TextButton(onPressed: _load, child: const Text('Réessayer')),
            ],
          ),
        ),
      );
    }

    final d = _detail!;
    return Scaffold(
      backgroundColor: ZWColors.fondPrincipal,
      bottomNavigationBar: const ZWBottomNavBar(currentIndex: 2),
      body: CustomScrollView(
        controller: _scrollCtrl,
        slivers: [
          _buildAppBar(d),
          SliverToBoxAdapter(child: _buildBody(d)),
        ],
      ),
      bottomSheet: _tab == 1 ? _buildStepButton(d) : null,
    );
  }

  // ── AppBar ──────────────────────────────────────────────────────────────────

  Widget _buildAppBar(RecetteDetail d) {
    return SliverAppBar(
      expandedHeight: 260,
      pinned: true,
      backgroundColor: ZWColors.fondPrincipal,
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6)],
          ),
          child: const Icon(Icons.arrow_back_rounded, color: ZWColors.brunFonce, size: 20),
        ),
      ),
      actions: [
        _circleBtn(Icons.favorite_border_rounded),
        const SizedBox(width: 4),
        GestureDetector(
          onTap: _shareRecette,
          child: _circleBtn(Icons.share_rounded),
        ),
        const SizedBox(width: 10),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: d.imageUrl != null
            ? Image.network(d.imageUrl!, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _imgPlaceholder())
            : _imgPlaceholder(),
      ),
    );
  }

  Widget _circleBtn(IconData icon) => Container(
    width: 36, height: 36,
    margin: const EdgeInsets.only(top: 8),
    decoration: BoxDecoration(
      color: Colors.white, shape: BoxShape.circle,
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6)],
    ),
    child: Icon(icon, color: ZWColors.brunFonce, size: 18),
  );

  Widget _imgPlaceholder() => Container(
    color: ZWColors.orangeLight,
    child: const Center(child: Icon(Icons.restaurant_rounded, color: ZWColors.orange, size: 60)),
  );

  // ── Corps ───────────────────────────────────────────────────────────────────

  Widget _buildBody(RecetteDetail d) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, _tab == 1 ? 140 : 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(d.nom,
            style: const TextStyle(
              fontSize: 22, fontWeight: FontWeight.w800,
              color: ZWColors.brunFonce, letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 10),
          _buildMeta(d),
          const SizedBox(height: 16),
          _buildNutritionCard(),
          const SizedBox(height: 24),
          _buildTabs(),
          const SizedBox(height: 16),
          _tab == 0 ? _buildIngredients(d) : _buildPreparation(d),
        ],
      ),
    );
  }

  // ── Méta ────────────────────────────────────────────────────────────────────

  Widget _buildMeta(RecetteDetail d) {
    return Wrap(
      spacing: 16,
      children: [
        _metaChip(Icons.access_time_rounded, '${d.tempsTotal} min', ZWColors.orange),
        _metaChip(Icons.bar_chart_rounded, d.niveauDifficulte, ZWColors.taupe),
        _metaChip(Icons.people_alt_outlined, '${d.nbPersonnes} pers.', ZWColors.taupe),
      ],
    );
  }

  Widget _metaChip(IconData icon, String label, Color color) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 15, color: color),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 13, color: ZWColors.taupe)),
    ]);
  }

  // ── Nutrition card ──────────────────────────────────────────────────────────

  Widget _buildNutritionCard() {
    final nutrition = _detail?.nutrition;

    final preview = nutrition != null
        ? '${nutrition.calories} kcal • ${nutrition.proteines.toStringAsFixed(0)}g prot • ${nutrition.glucides.toStringAsFixed(0)}g gluc • ${nutrition.lipides.toStringAsFixed(0)}g lip'
        : 'Non disponible';

    return GestureDetector(
      onTap: nutrition != null ? () => _showNutritionSheet(nutrition) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: ZWColors.vertBasilic.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ZWColors.vertBasilic.withOpacity(0.2)),
        ),
        child: Row(children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: ZWColors.vertBasilic.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.info_outline_rounded, color: ZWColors.vertBasilic, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Informations nutritionnelles',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: ZWColors.brunFonce)),
                const SizedBox(height: 2),
                Text(preview,
                  style: TextStyle(fontSize: 11, color: ZWColors.taupe.withOpacity(0.8))),
              ],
            ),
          ),
          if (nutrition != null)
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: ZWColors.vertBasilic),
        ]),
      ),
    );
  }

  // ── Nutrition BottomSheet ───────────────────────────────────────────────────

  void _showNutritionSheet(NutritionInfo n) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: ZWColors.fondPrincipal,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: ZWColors.taupe.withOpacity(0.3),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),

            // Titre
            Row(children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: ZWColors.vertBasilic.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.local_fire_department_rounded,
                  color: ZWColors.vertBasilic, size: 22),
              ),
              const SizedBox(width: 12),
              const Text('Valeurs nutritionnelles',
                style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w800,
                  color: ZWColors.brunFonce,
                )),
            ]),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Pour ${_detail!.nbPersonnes} personne${_detail!.nbPersonnes > 1 ? 's' : ''}',
                style: TextStyle(fontSize: 12, color: ZWColors.taupe.withOpacity(0.7)),
              ),
            ),
            const SizedBox(height: 24),

            // Ligne 1 : Calories + Protéines
            Row(children: [
              _nutriTile('🔥', 'Calories', '${n.calories}', 'kcal', ZWColors.orange),
              const SizedBox(width: 12),
              _nutriTile('💪', 'Protéines', n.proteines.toStringAsFixed(1), 'g', ZWColors.vertBasilic),
            ]),
            const SizedBox(height: 12),

            // Ligne 2 : Glucides + Lipides
            Row(children: [
              _nutriTile('🌾', 'Glucides', n.glucides.toStringAsFixed(1), 'g', ZWColors.safran),
              const SizedBox(width: 12),
              _nutriTile('🫒', 'Lipides', n.lipides.toStringAsFixed(1), 'g', ZWColors.taupe),
            ]),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _nutriTile(String emoji, String label, String value, String unit, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 8),
            Text(value,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
            Text(unit,
              style: TextStyle(fontSize: 11, color: color.withOpacity(0.7))),
            const SizedBox(height: 4),
            Text(label,
              style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: ZWColors.brunFonce)),
          ],
        ),
      ),
    );
  }

  // ── Onglets ─────────────────────────────────────────────────────────────────

  Widget _buildTabs() {
    return Row(children: [
      _tabChip('Ingrédients', 0),
      const SizedBox(width: 10),
      _tabChip('Préparation', 1),
    ]);
  }

  Widget _tabChip(String label, int index) {
    final active = _tab == index;
    return GestureDetector(
      onTap: () => setState(() {
        _tab = index;
        if (index == 1) _currentStep = 0;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
        decoration: BoxDecoration(
          color: active ? ZWColors.orange : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: active
              ? [BoxShadow(color: ZWColors.orange.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))]
              : [],
        ),
        child: Text(label, style: TextStyle(
          fontSize: 13, fontWeight: FontWeight.w600,
          color: active ? Colors.white : ZWColors.taupe,
        )),
      ),
    );
  }

  // ── Onglet Ingrédients ──────────────────────────────────────────────────────

  Widget _buildIngredients(RecetteDetail d) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'Pour ${d.nbPersonnes} personne${d.nbPersonnes > 1 ? 's' : ''}',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: ZWColors.taupe),
          ),
        ),
        ...d.ingredients.map((ing) => _IngredientRow(ingredient: ing)),
      ],
    );
  }

  // ── Onglet Préparation ──────────────────────────────────────────────────────

  Widget _buildPreparation(RecetteDetail d) {
    if (d.instructions.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Aucune étape disponible',
            style: TextStyle(color: ZWColors.taupe, fontSize: 14)),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildProgressBar(d),
        const SizedBox(height: 16),
        ...d.instructions.asMap().entries.map((entry) => _StepRow(
          key: _stepKeys[entry.key],
          index: entry.key,
          text: entry.value,
          isActive: entry.key == _currentStep,
          isDone: entry.key < _currentStep,
          onTap: () => setState(() => _currentStep = entry.key),
        )),
      ],
    );
  }

  Widget _buildProgressBar(RecetteDetail d) {
    final total    = d.instructions.length;
    final progress = total > 0 ? (_currentStep + 1) / total : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Étape ${_currentStep + 1} / $total',
              style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w700, color: ZWColors.brunFonce)),
            Text('${(progress * 100).round()}%',
              style: const TextStyle(
                fontSize: 13, color: ZWColors.orange, fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: ZWColors.beigeInput,
            valueColor: const AlwaysStoppedAnimation<Color>(ZWColors.orange),
          ),
        ),
      ],
    );
  }

  // ── Bouton Étape suivante ───────────────────────────────────────────────────

  Widget _buildStepButton(RecetteDetail d) {
    final isLast = _currentStep >= d.instructions.length - 1;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      decoration: BoxDecoration(
        color: ZWColors.fondPrincipal,
        boxShadow: [BoxShadow(
          color: Colors.black.withOpacity(0.06),
          blurRadius: 10,
          offset: const Offset(0, -4),
        )],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: isLast ? null : _nextStep,
          style: ElevatedButton.styleFrom(
            backgroundColor: isLast ? ZWColors.taupe.withOpacity(0.3) : ZWColors.orange,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isLast ? 'Recette terminée ✓' : 'Étape suivante',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              if (!isLast) ...[
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Ligne ingrédient ─────────────────────────────────────────────────────────

class _IngredientRow extends StatelessWidget {
  final IngredientLigne ingredient;
  const _IngredientRow({required this.ingredient});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(
          color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2),
        )],
      ),
      child: Row(children: [
        Container(
          width: 28, height: 28,
          decoration: BoxDecoration(
            color: ingredient.disponible
                ? ZWColors.vertBasilic.withOpacity(0.12)
                : ZWColors.orange.withOpacity(0.10),
            shape: BoxShape.circle,
          ),
          child: Icon(
            ingredient.disponible ? Icons.check_rounded : Icons.close_rounded,
            size: 16,
            color: ingredient.disponible ? ZWColors.vertBasilic : ZWColors.orange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(ingredient.nom,
            style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w500,
              color: ingredient.disponible
                  ? ZWColors.brunFonce
                  : ZWColors.brunFonce.withOpacity(0.6),
            ),
          ),
        ),
        Text(
          ingredient.quantiteBase > 0
              ? '${ingredient.quantiteBase % 1 == 0 ? ingredient.quantiteBase.round() : ingredient.quantiteBase.toStringAsFixed(1)} ${ingredient.unite}'.trim()
              : ingredient.unite,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: ZWColors.taupe),
        ),
      ]),
    );
  }
}

// ─── Étape préparation ────────────────────────────────────────────────────────

class _StepRow extends StatelessWidget {
  final int index;
  final String text;
  final bool isActive;
  final bool isDone;
  final VoidCallback onTap;

  const _StepRow({
    super.key,
    required this.index,
    required this.text,
    required this.isActive,
    required this.isDone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isActive
              ? ZWColors.orange.withOpacity(0.06)
              : isDone
                  ? ZWColors.vertBasilic.withOpacity(0.05)
                  : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive
                ? ZWColors.orange
                : isDone
                    ? ZWColors.vertBasilic.withOpacity(0.4)
                    : Colors.transparent,
            width: isActive ? 1.5 : 1,
          ),
          boxShadow: [BoxShadow(
            color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2),
          )],
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 30, height: 30,
            decoration: BoxDecoration(
              color: isActive
                  ? ZWColors.orange
                  : isDone
                      ? ZWColors.vertBasilic
                      : ZWColors.beigeInput,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: isDone
                  ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                  : Text('${index + 1}',
                      style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700,
                        color: isActive ? Colors.white : ZWColors.taupe,
                      )),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(text,
                style: TextStyle(
                  fontSize: 13,
                  color: isActive
                      ? ZWColors.brunFonce
                      : isDone
                          ? ZWColors.taupe
                          : ZWColors.brunFonce.withOpacity(0.7),
                  height: 1.55,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}