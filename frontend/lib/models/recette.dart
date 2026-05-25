// lib/models/recette.dart

// ─── Informations nutritionnelles ────────────────────────────────────────────

class NutritionInfo {
  final int calories;
  final double proteines;
  final double glucides;
  final double lipides;

  NutritionInfo({
    required this.calories,
    required this.proteines,
    required this.glucides,
    required this.lipides,
  });

  factory NutritionInfo.fromJson(Map<String, dynamic> json) => NutritionInfo(
    calories:  (json['calories']  as num).toInt(),
    proteines: (json['proteines'] as num).toDouble(),
    glucides:  (json['glucides']  as num).toDouble(),
    lipides:   (json['lipides']   as num).toDouble(),
  );
}

// ─── Recette (liste) ──────────────────────────────────────────────────────────

class Recette {
  final int id;
  final String nom;
  final String niveauDifficulte;
  final int tempsPreparation;
  final int compatibilite;
  final String? imageUrl;
  final int nbManquants;
  final int nombrePersonnes;

  Recette({
    required this.id,
    required this.nom,
    required this.niveauDifficulte,
    required this.tempsPreparation,
    required this.compatibilite,
    this.imageUrl,
    this.nbManquants = 0,
    this.nombrePersonnes = 4,
  });

  factory Recette.fromJson(Map<String, dynamic> json) => Recette(
    id:               json['id'],
    nom:              json['nom'],
    niveauDifficulte: json['niveauDifficulte'] ?? json['niveau_difficulte'] ?? '',
    tempsPreparation: json['tempsPreparation'] ?? json['temps_preparation'] ?? 0,
    compatibilite:    json['compatibilite'] ?? 0,
    imageUrl:         json['image_url'],
    nbManquants:      json['manquants'] ?? json['nb_manquants'] ?? 0,
    nombrePersonnes:  json['nombre_personnes'] ?? 4,
  );
}

// ─── Détail complet d'une recette ─────────────────────────────────────────────

class RecetteDetail {
  final int id;
  final String nom;
  final String? description;
  final String niveauDifficulte;
  final int tempsPreparation;
  final int? tempsCuisson;
  final String? imageUrl;
  final int compatibilite;
  final int nbPersonnes;
  final List<String> instructions;
  final List<IngredientLigne> ingredients;
  final NutritionInfo? nutrition;

  RecetteDetail({
    required this.id,
    required this.nom,
    this.description,
    required this.niveauDifficulte,
    required this.tempsPreparation,
    this.tempsCuisson,
    this.imageUrl,
    required this.compatibilite,
    required this.nbPersonnes,
    required this.instructions,
    required this.ingredients,
    this.nutrition,
  });

  int get tempsTotal => tempsPreparation + (tempsCuisson ?? 0);

  factory RecetteDetail.fromJson(Map<String, dynamic> json) => RecetteDetail(
    id:               json['id'],
    nom:              json['nom'],
    description:      json['description'],
    niveauDifficulte: json['niveauDifficulte'] ?? json['niveau_difficulte'] ?? '',
    tempsPreparation: json['tempsPreparation'] ?? json['temps_preparation'] ?? 0,
    tempsCuisson:     json['tempsCuisson'] ?? json['temps_cuisson'],
    imageUrl:         json['image_url'],
    compatibilite:    json['compatibilite'] ?? 0,
    nbPersonnes:      json['nombre_personnes'] ?? 4,
    instructions: (json['instructions'] is List)
        ? (json['instructions'] as List).map((e) => e.toString()).toList()
        : [],
    ingredients: (json['ingredients'] is List)
        ? (json['ingredients'] as List)
            .map((e) => IngredientLigne.fromJson(e))
            .toList()
        : [],
    nutrition: json['nutrition'] != null
        ? NutritionInfo.fromJson(json['nutrition'])
        : null,
  );
}

// ─── Ligne d'ingrédient dans le détail ───────────────────────────────────────

class IngredientLigne {
  final int id;
  final String nom;
  final double quantiteBase;
  final String unite;
  final bool disponible;

  IngredientLigne({
    required this.id,
    required this.nom,
    required this.quantiteBase,
    required this.unite,
    required this.disponible,
  });

  String quantiteScalee(int nbPersonnesCourant, int nbPersonnesBase) {
    if (quantiteBase <= 0 || nbPersonnesBase <= 0) return unite;
    final scaled = quantiteBase * nbPersonnesCourant / nbPersonnesBase;
    if (scaled == scaled.roundToDouble()) {
      return '${scaled.round()} $unite'.trim();
    }
    return '${scaled.toStringAsFixed(1)} $unite'.trim();
  }

  factory IngredientLigne.fromJson(Map<String, dynamic> json) => IngredientLigne(
    id:           json['id'],
    nom:          json['nom'],
    quantiteBase: double.tryParse(json['quantite']?.toString() ?? '0') ?? 0,
    unite:        json['unite']?.toString() ?? '',
    disponible:   json['disponible'] ?? false,
  );
}