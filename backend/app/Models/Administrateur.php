<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;
 
class Administrateur extends Model
{
    protected $fillable = ['nom', 'email', 'password', 'api_token'];
 
    protected $hidden = ['password'];
 
    public function recettes()
    {
        return $this->hasMany(Recette::class, 'administrateur_id');
    }
 
    // Génère un token unique pour l'admin
    public static function generateToken(): string
    {
        return Str::random(60);
    }
}
 