<?php
// app/Http/Controllers/Api/AdminRecetteController.php
namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use App\Models\Recette;
use App\Models\Ingredient;

class AdminRecetteController extends Controller
{
    // GET /api/admin/recettes
    public function index()
    {
        $recettes = Recette::with('ingredients')
            ->latest()
            ->get()
            ->map(fn($r) => $this->format($r));

        return response()->json($recettes);
    }

    // POST /api/admin/recettes
    public function store(Request $request)
    {
        $request->validate([
            'nom'              => 'required|string|max:255',
            'description'      => 'nullable|string',
            'niveauDifficulte' => 'required|in:Facile,Moyen,Difficile',
            'tempsPreparation' => 'required|integer|min:1',
            'tempsCuisson'     => 'nullable|integer|min:0',
            'origineCulinaires'=> 'nullable|string|max:100',
            'instructions'     => 'nullable|array',
            'instructions.*'   => 'string',
            'image'            => 'nullable|image|mimes:jpeg,png,jpg,webp|max:4096',
            'ingredients'      => 'nullable|array',
            'ingredients.*.id' => 'required|integer|exists:ingredients,id',
            'ingredients.*.quantite' => 'required|string',
        ]);

        // SCRUM-142 : Upload image vers storage/app/public/recettes
        $imageUrl = null;
        if ($request->hasFile('image')) {
            $path     = $request->file('image')->store('recettes', 'public');
            $imageUrl = Storage::url($path); // /storage/recettes/xxx.jpg
        }

        // Récupère admin depuis middleware OU depuis le champ du formulaire
        $admin = $request->admin;
        $administrateurId = $admin?->id ?? (int)$request->input("administrateur_id", 1);

        $recette = Recette::create([
            'nom'               => $request->nom,
            'description'       => $request->description,
            'niveauDifficulte'  => $request->niveauDifficulte,
            'tempsPreparation'  => $request->tempsPreparation,
            'tempsCuisson'      => $request->tempsCuisson,
            'origineCulinaires' => $request->origineCulinaires,
            'instructions'      => json_encode($request->instructions ?? []),
            'image_url'         => $imageUrl,
            'administrateur_id' => $administrateurId,
        ]);

        // Attache les ingrédients avec quantités
        if ($request->has('ingredients')) {
            foreach ($request->ingredients as $ing) {
                $recette->ingredients()->attach($ing['id'], ['quantite' => $ing['quantite']]);
            }
        }

        return response()->json([
            'message' => 'Recette créée avec succès',
            'recette' => $this->format($recette->load('ingredients')),
        ], 201);
    }

    // PUT /api/admin/recettes/{id}
    public function update(Request $request, int $id)
    {
        $recette = Recette::findOrFail($id);

        $request->validate([
            'nom'              => 'sometimes|string|max:255',
            'description'      => 'nullable|string',
            'niveauDifficulte' => 'sometimes|in:Facile,Moyen,Difficile',
            'tempsPreparation' => 'sometimes|integer|min:1',
            'tempsCuisson'     => 'nullable|integer|min:0',
            'instructions'     => 'nullable|array',
            'image'            => 'nullable|image|mimes:jpeg,png,jpg,webp|max:4096',
            'ingredients'      => 'nullable|array',
        ]);

        if ($request->hasFile('image')) {
            // Supprime l'ancienne image
            if ($recette->image_url) {
                $oldPath = str_replace('/storage/', '', $recette->image_url);
                Storage::disk('public')->delete($oldPath);
            }
            $path = $request->file('image')->store('recettes', 'public');
            $recette->image_url = Storage::url($path);
        }

        $recette->fill($request->only([
            'nom', 'description', 'niveauDifficulte',
            'tempsPreparation', 'tempsCuisson', 'origineCulinaires',
        ]));

        if ($request->has('instructions')) {
            $recette->instructions = json_encode($request->instructions);
        }

        $recette->save();

        if ($request->has('ingredients')) {
            $sync = [];
            foreach ($request->ingredients as $ing) {
                $sync[$ing['id']] = ['quantite' => $ing['quantite']];
            }
            $recette->ingredients()->sync($sync);
        }

        return response()->json([
            'message' => 'Recette mise à jour',
            'recette' => $this->format($recette->load('ingredients')),
        ]);
    }

    // DELETE /api/admin/recettes/{id}
    public function destroy(int $id)
    {
        $recette = Recette::findOrFail($id);
        $recette->delete(); // soft delete (table a softDeletes)

        return response()->json(['message' => 'Recette supprimée']);
    }

    private function format(Recette $r): array
    {
        return [
            'id'               => $r->id,
            'nom'              => $r->nom,
            'description'      => $r->description,
            'niveauDifficulte' => $r->niveauDifficulte,
            'tempsPreparation' => $r->tempsPreparation,
            'tempsCuisson'     => $r->tempsCuisson,
            'origineCulinaires'=> $r->origineCulinaires,
            'image_url'        => $r->image_url,
            'instructions'     => json_decode($r->instructions ?? '[]'),
            'ingredients'      => $r->ingredients->map(fn($i) => [
                'id'       => $i->id,
                'nom'      => $i->nom,
                'quantite' => $i->pivot->quantite,
            ])->values(),
        ];
    }
}