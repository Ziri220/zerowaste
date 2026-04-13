<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Recipe;
use App\Models\User;
use App\Models\Categorie;
use Illuminate\Support\Str;
use Faker\Factory as Faker;

class RecipesSeeder extends Seeder
{
    public function run(): void
    {
        $faker = Faker::create();

        $users = User::all();
        $categories = Categorie::all();

        $imagePath = public_path('storage/recipes/featured');

        $images = file_exists($imagePath)
            ? array_values(array_filter(scandir($imagePath), fn($f) =>
            is_file($imagePath . '/' . $f)))
            : [];

        $titles = [
            "Grilled Chicken Bowl",
            "Creamy Garlic Pasta",
            "Spicy Beef Tacos",
            "Healthy Avocado Toast",
            "Classic Pancakes",
            "Roasted Salmon Plate",
            "Vegetable Stir Fry",
            "Chocolate Lava Cake"
        ];

        $recipes = [];

        for ($i = 0; $i < 40; $i++) {
            $title = $faker->randomElement($titles) . " " . ($i + 1);

            $recipes[] = [
                'user_id' => $users->random()->id,
                'categorie_id' => $categories->random()->id,
                'title' => $title,
                'description_title' => "How to make $title",
                'quote' => $faker->sentence(8),
                'read_time' => rand(5, 20),
                'excerpt' => $faker->sentence(15),
                'difficulty' => $faker->randomElement(['easy', 'medium', 'hard']),
                'slug' => Str::slug($title),
                'paragraphs' => implode("\n\n", $faker->paragraphs(4)),
                'notes' => $faker->optional()->sentence(),
                'pdf_ingredients' => "/storage/recipes/pdfs/sample.pdf",
                'sub_heading_1' => 'Preparation',
                'sub_heading_2' => 'Cooking',
                'featured_image' => $images ? "/storage/recipes/featured/" . $faker->randomElement($images) : null,
                'thumb' => $images ? "/storage/recipes/featured/" . $faker->randomElement($images) : null,
                'viewsCount' => rand(10, 5000),
                'likesCount' => rand(0, 500),
                'status' => $faker->randomElement(['published', 'published', 'draft']),
                'created_at' => now(),
                'updated_at' => now()
            ];
        }

        Recipe::insert($recipes);
    }
}
