<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Recette;
use App\Models\IntervalleTemps;
use App\Services\UnitConverter;

class RecetteController extends Controller
{
    // POST /api/recettes/suggest
    public function suggest(Request $request)
    {
        $request->validate([
            'ingredients'          => 'required|array|min:1',
            'ingredients.*.id'     => 'required|integer|exists:ingredients,id',
            'ingredients.*.quantite' => 'nullable|numeric',
            'ingredients.*.unite'  => 'nullable|string',
            'nombre_personnes'     => 'nullable|integer|min:1|max:50',
            'intervalle_temps_id'  => 'nullable|integer|exists:intervalles_temps,id',
        ]);

        $userIngredients = $request->ingredients;
        $nombrePersonnes = $request->nombre_personnes ?? 4;
        $intervalleId = $request->intervalle_temps_id;

        $query = Recette::with('ingredients');
        
        if ($intervalleId) {
            $intervalle = IntervalleTemps::find($intervalleId);
            if ($intervalle) {
                $query->whereBetween('tempsPreparation', 
                    [$intervalle->duree_min, $intervalle->duree_max]
                );
            }
        }
        
        $recettes = $query->get();

        // ── Calcul compatibilité avec scaling nombre de personnes ─────────────
        $mapped = $recettes->map(function ($recette) use ($userIngredients, $nombrePersonnes) {
            $totalIngredients = $recette->ingredients->count();
            $matchingCount    = 0;
            $manquants        = [];

            // Facteur de scaling (recette prévue pour N personnes → adapter aux personnes demandées)
            $basePersonnes  = $recette->nombre_personnes ?? 4;
            $scaleFactor    = $basePersonnes > 0 ? $nombrePersonnes / $basePersonnes : 1;

            foreach ($recette->ingredients as $recetteIng) {
                $found = false;

                foreach ($userIngredients as $userIng) {
                    if ($userIng['id'] == $recetteIng->id) {
                        if (
                            isset($userIng['quantite'], $userIng['unite']) &&
                            isset($recetteIng->pivot->quantite, $recetteIng->pivot->unite)
                        ) {
                            // Quantité requise scalée selon nb personnes
                            $requiredQty = ($recetteIng->pivot->quantite ?? 0) * $scaleFactor;

                            if (UnitConverter::hasEnough(
                                $userIng['quantite'],
                                $userIng['unite'],
                                $requiredQty,
                                $recetteIng->pivot->unite
                            )) {
                                $matchingCount++;
                                $found = true;
                            }
                        } else {
                            // Pas de quantité spécifiée → on compte juste l'ingrédient
                            $matchingCount++;
                            $found = true;
                        }
                        break;
                    }
                }

                if (!$found) {
                    $manquants[] = $recetteIng->nom;
                }
            }

            $compatibilite = $totalIngredients > 0
                ? round(($matchingCount / $totalIngredients) * 100)
                : 0;

            return [
                'id'                    => $recette->id,
                'nom'                   => $recette->nom,
                'image_url'             => $recette->image_url,
                'niveauDifficulte'      => $recette->niveauDifficulte,
                'tempsPreparation'      => $recette->tempsPreparation,
                'nombre_personnes'      => $nombrePersonnes,   // ← nb personnes demandé
                'base_personnes'        => $basePersonnes,     // ← nb personnes de base
                'compatibilite'         => $compatibilite,
                'matching'              => $matchingCount,
                'manquants'             => count($manquants),
                'ingredients_manquants' => $manquants,
            ];
        });

        // ── Trier : recettes avec au moins 1 match d'abord ───────────────────
        $suggestions = $mapped
            ->filter(fn($r) => $r['matching'] >= 1)
            ->sortByDesc('compatibilite')
            ->values();

        $noMatch = false;

        if ($suggestions->isEmpty()) {
            $noMatch     = true;
            $suggestions = $mapped
                ->sortByDesc('compatibilite')
                ->take(5)
                ->values();
        }

        return response()->json([
            'suggestions'     => $suggestions,
            'nb_recettes'     => $suggestions->count(),
            'no_match'        => $noMatch,
            'nombre_personnes' => $nombrePersonnes,
        ]);
    }

    // GET /api/recettes
    public function index()
    {
        $recettes = Recette::with('ingredients')->get()->map(function ($recette) {
            return [
                'id'               => $recette->id,
                'nom'              => $recette->nom,
                'image_url'        => $recette->image_url,
                'niveauDifficulte' => $recette->niveauDifficulte,
                'tempsPreparation' => $recette->tempsPreparation,
                'nombre_personnes' => $recette->nombre_personnes ?? 4,
                'compatibilite'    => 0,
                'manquants'        => 0,
            ];
        });

        return response()->json($recettes);
    }

    // GET /api/recettes/{id}
    // GET /api/recettes/{id}
public function show(int $id)
{
    $recette = Recette::with(['ingredients', 'informationsNutritionnelles'])->findOrFail($id);

    $ingredients = $recette->ingredients->map(function ($ing) {
        return [
            'id'         => $ing->id,
            'nom'        => $ing->nom,
            'quantite'   => $ing->pivot->quantite ?? '',
            'unite'      => $ing->pivot->unite ?? '',
            'disponible' => false,
        ];
    });

    $instructions = [];
    if ($recette->instructions) {
        $decoded      = json_decode($recette->instructions, true);
        $instructions = is_array($decoded) ? $decoded : [];
    }

    return response()->json([
        'id'               => $recette->id,
        'nom'              => $recette->nom,
        'description'      => $recette->description,
        'image_url'        => $recette->image_url,
        'niveauDifficulte' => $recette->niveauDifficulte,
        'tempsPreparation' => $recette->tempsPreparation,
        'tempsCuisson'     => $recette->tempsCuisson,
        'nombre_personnes' => $recette->nombre_personnes ?? 4,
        'compatibilite'    => 0,
        'instructions'     => $instructions,
        'ingredients'      => $ingredients->values(),
        'nutrition'        => $recette->informationsNutritionnelles ? [  // ← ICI
            'calories'  => $recette->informationsNutritionnelles->calories,
            'proteines' => $recette->informationsNutritionnelles->proteines,
            'glucides'  => $recette->informationsNutritionnelles->glucides,
            'lipides'   => $recette->informationsNutritionnelles->lipides,
        ] : null,
    ]);
}

    // GET /api/intervalles-temps
    public function getIntervallesTemps()
    {
        $intervalles = IntervalleTemps::orderBy('duree_min')->get();
        return response()->json($intervalles);
    }
}