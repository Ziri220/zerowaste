<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Recipe;
use App\Models\RecipeStep;
use Faker\Factory as Faker;

class RecipeStepsSeeder extends Seeder
{
    public function run(): void
    {
        $faker = Faker::create();
        $recipes = Recipe::all();

        foreach ($recipes as $recipe) {

            $stepsCount = rand(3, 7);

            for ($i = 1; $i <= $stepsCount; $i++) {
                RecipeStep::create([
                    'recipe_id' => $recipe->id,
                    'step_number' => $i,
                    'title' => "Step $i",
                    'content' => $faker->paragraph(3),
                    'image' => null
                ]);
            }
        }
    }
}
