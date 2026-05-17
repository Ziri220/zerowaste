// lib/widgets/ingredient_card.dart
import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../core/theme/colors.dart';

class IngredientCard extends StatelessWidget {
  final Ingredient ingredient;
  final VoidCallback onTap;

  const IngredientCard({
    super.key,
    required this.ingredient,
    required this.onTap,
  });

  // Vérifie si c'est une URL (PNG/JPG depuis flaticon) ou du code SVG
  bool get _isUrl {
    final icon = ingredient.svgIcon ?? '';
    return icon.startsWith('http://') || icon.startsWith('https://');
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: ingredient.selectionne ? ZWColors.orangeLight : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: ingredient.selectionne ? ZWColors.orange : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildIcon(),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                ingredient.nom,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: ingredient.selectionne
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: ZWColors.brunFonce,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon() {
    if (ingredient.svgIcon == null || ingredient.svgIcon!.isEmpty) {
      // Pas d'icône → emoji générique selon le nom
      return Text(
        _emojiForIngredient(ingredient.nom),
        style: const TextStyle(fontSize: 30),
      );
    }

    if (_isUrl) {
      // URL PNG/JPG (flaticon) → Image.network avec colorFilter si sélectionné
      return ColorFiltered(
        colorFilter: ingredient.selectionne
            ? const ColorFilter.mode(ZWColors.orange, BlendMode.srcIn)
            : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
        child: Image.network(
          ingredient.svgIcon!,
          width: 36,
          height: 36,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Text(
            _emojiForIngredient(ingredient.nom),
            style: const TextStyle(fontSize: 30),
          ),
          loadingBuilder: (_, child, progress) => progress == null
              ? child
              : SizedBox(
            width: 36,
            height: 36,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: ZWColors.orange.withOpacity(0.4),
            ),
          ),
        ),
      );
    }

    // Code SVG raw → fallback emoji (ne devrait plus arriver avec flaticon)
    return Text(
      _emojiForIngredient(ingredient.nom),
      style: const TextStyle(fontSize: 30),
    );
  }

  // Emoji de fallback si l'image ne charge pas
  String _emojiForIngredient(String nom) {
    final n = nom.toLowerCase();
    if (n.contains('tomate'))     return '🍅';
    if (n.contains('oignon'))     return '🧅';
    if (n.contains('carotte'))    return '🥕';
    if (n.contains('courgette'))  return '🥒';
    if (n.contains('pomme'))      return '🥔';
    if (n.contains('poivron'))    return '🫑';
    if (n.contains('aubergine'))  return '🍆';
    if (n.contains('poulet'))     return '🍗';
    if (n.contains('bœuf') || n.contains('boeuf')) return '🥩';
    if (n.contains('œuf') || n.contains('oeuf'))   return '🥚';
    if (n.contains('thon'))       return '🐟';
    if (n.contains('lentille'))   return '🫘';
    if (n.contains('pois'))       return '🫛';
    if (n.contains('cumin') || n.contains('paprika') || n.contains('curcuma') || n.contains('coriandre')) return '🌿';
    return '🥗';
  }
}