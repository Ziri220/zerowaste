<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Recipe;
use App\Models\Ingredient;
use Illuminate\Support\Facades\DB;

class RecipeIngredientsSeeder extends Seeder
{
    public function run(): void
    {
        $recipes = Recipe::all();
        $ingredients = Ingredient::all();

        $units = ['g', 'kg', 'ml', 'tbsp', 'tsp', 'cup'];

        foreach ($recipes as $recipe) {

            $selected = $ingredients->random(rand(4, 8));

            foreach ($selected as $ingredient) {
                DB::table('recipe_ingredient')->insert([
                    'recipe_id' => $recipe->id,
                    'ingredient_id' => $ingredient->id,
                    'quantity' => rand(1, 500) . ' ' . $units[array_rand($units)]
                ]);
            }
        }
    }
}
