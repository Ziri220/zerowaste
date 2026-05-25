<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Recette extends Model
{
    use HasFactory, SoftDeletes;

    protected $fillable = [
        'nom',
        'description',
        'niveauDifficulte',
        'tempsPreparation',
        'tempsCuisson',
        'origineCulinaires',
        'instructions',
        'image_url',
        'administrateur_id',
        'nombre_personnes',         // ← ajouté
        'informations_nutritionnelles_id',
    ];

    public function ingredients()
    {
        return $this->belongsToMany(
            Ingredient::class,
            'recette_ingredient',
            'recette_id',
            'ingredient_id'
        )
        ->withPivot('quantite', 'unite')
        ->withTimestamps();
    }

    public function informationsNutritionnelles()
    {
        return $this->belongsTo(InformationsNutritionnelles::class, 'informations_nutritionnelles_id');
    }
}