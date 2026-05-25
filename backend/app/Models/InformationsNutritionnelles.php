<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class InformationsNutritionnelles extends Model
{
    protected $table = 'informations_nutritionnelles';

    protected $fillable = [
        'calories',
        'proteines',
        'glucides',
        'lipides',
    ];

    public function recette()
    {
        return $this->hasOne(Recette::class, 'informations_nutritionnelles_id');
    }
}