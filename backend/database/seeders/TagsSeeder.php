<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Tag;

class TagsSeeder extends Seeder
{
    public function run(): void
    {
        $tags = [
            ['name' => 'Quick', 'color' => 'primary-soft'],
            ['name' => 'Easy', 'color' => 'success-soft'],
            ['name' => 'Spicy', 'color' => 'danger-soft'],
            ['name' => 'Vegetarian', 'color' => 'success-soft'],
            ['name' => 'High Protein', 'color' => 'info-soft'],
            ['name' => 'Low Carb', 'color' => 'warning-soft'],
            ['name' => 'Gluten Free', 'color' => 'dark-soft'],
        ];

        foreach ($tags as $tag) {
            Tag::create($tag);
        }
    }
}
