<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Recipe;
use App\Models\Tag;
use Illuminate\Support\Facades\DB;

class RecipeTagsSeeder extends Seeder
{
    public function run(): void
    {
        $recipes = Recipe::all();
        $tags = Tag::all();

        foreach ($recipes as $recipe) {

            $selectedTags = $tags->random(rand(1, 3));

            foreach ($selectedTags as $tag) {
                DB::table('recipe_tag')->insert([
                    'recipe_id' => $recipe->id,
                    'tag_id' => $tag->id
                ]);
            }
        }
    }
}
