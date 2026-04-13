<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Recipe;
use App\Models\User;
use Illuminate\Support\Facades\DB;

class LikesSeeder extends Seeder
{
    public function run(): void
    {
        $recipes = Recipe::all();
        $users = User::all();

        foreach ($recipes as $recipe) {

            $likers = $users->random(rand(1, 10));

            foreach ($likers as $user) {
                DB::table('likes')->insertOrIgnore([
                    'user_id' => $user->id,
                    'recipe_id' => $recipe->id
                ]);
            }
        }
    }
}
