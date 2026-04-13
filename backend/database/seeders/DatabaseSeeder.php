<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $this->call([
            UsersSeeder::class,
            CategorieSeeder::class,
            IngredientSeeder::class,
            TagsSeeder::class,

            RecipesSeeder::class,
            RecipeStepsSeeder::class,
            RecipeIngredientsSeeder::class,
            RecipeTagsSeeder::class,

            CommentsSeeder::class,
            LikesSeeder::class,
            RecipeImagesSeeder::class,
            UserIngredientsSeeder::class,
        ]);
    }
}
