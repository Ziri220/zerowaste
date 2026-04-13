<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Comment;
use App\Models\Recipe;
use App\Models\User;
use Faker\Factory as Faker;

class CommentsSeeder extends Seeder
{
    public function run(): void
    {
        $faker = Faker::create();
        $recipes = Recipe::all();
        $users = User::all();

        foreach ($recipes as $recipe) {

            $comments = [];

            for ($i = 0; $i < rand(2, 6); $i++) {

                $comment = Comment::create([
                    'recipe_id' => $recipe->id,
                    'user_id' => $users->random()->id,
                    'content' => $faker->sentence(12),
                    'status' => 'approved'
                ]);

                if (rand(0, 1)) {
                    Comment::create([
                        'recipe_id' => $recipe->id,
                        'user_id' => $users->random()->id,
                        'content' => $faker->sentence(10),
                        'parent_id' => $comment->id,
                        'status' => 'approved'
                    ]);
                }
            }
        }
    }
}
