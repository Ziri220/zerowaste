<?php

namespace App\Models;

// use Illuminate\Contracts\Auth\MustVerifyEmail;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, Notifiable; // <- add HasApiTokens

    protected $guarded = [];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    // RELATIONSHIPS

    public function recipes()
    {
        return $this->hasMany(Recipe::class);
    }

    public function comments()
    {
        return $this->hasMany(Comment::class);
    }

    public function likes()
    {
        return $this->hasMany(Like::class);
    }

    public function ingredients()
    {
        return $this->belongsToMany(Ingredient::class, 'user_ingredient')
            ->withPivot('quantity')
            ->withTimestamps();
    }
}