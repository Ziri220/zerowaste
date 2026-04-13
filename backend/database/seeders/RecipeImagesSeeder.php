<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Recipe;
use App\Models\RecipeImage;

class RecipeImagesSeeder extends Seeder
{
    public function run(): void
    {
        $recipes = Recipe::all();

        foreach ($recipes as $recipe) {

            for ($i = 0; $i < rand(2, 5); $i++) {
                RecipeImage::create([
                    'recipe_id' => $recipe->id,
                    'path' => "/storage/recipes/gallery/sample.jpg",
                    'type' => 'gallery'
                ]);
            }
        }
    }
}
