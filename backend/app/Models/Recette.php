<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Recette extends Model
{
    use HasFactory;

    protected $fillable = [
    'nom',
    'description',
    'niveauDifficulte',
    'tempsPreparation',
    'tempsCuisson',
    'origineCulinaires',
    'instructions',
    'image_url',
    'administrateur_id'
];

    public function ingredients()
    {
        return $this->belongsToMany(Ingredient::class, 'recette_ingredient', 'recette_id', 'ingredient_id')
                    ->withPivot('quantite', 'unite')
                    ->withTimestamps();
    }
}