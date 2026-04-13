<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\User;
use App\Models\Ingredient;
use Illuminate\Support\Facades\DB;

class UserIngredientsSeeder extends Seeder
{
    public function run(): void
    {
        $users = User::all();
        $ingredients = Ingredient::all();

        foreach ($users as $user) {

            $owned = $ingredients->random(rand(5, 12));

            foreach ($owned as $ingredient) {
                DB::table('user_ingredient')->insert([
                    'user_id' => $user->id,
                    'ingredient_id' => $ingredient->id,
                    'quantity' => rand(1, 5) . ' units'
                ]);
            }
        }
    }
}
