<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('recipes', function (Blueprint $table) {
            $table->id();

            $table->foreignId('user_id')
                ->constrained()
                ->cascadeOnDelete();

            $table->foreignId('categorie_id')
                ->constrained()
                ->cascadeOnDelete();

            $table->string('title', 100);
            $table->string('description_title', 300);
            $table->string('quote');

            $table->smallInteger('read_time')->nullable();
            $table->string('excerpt', 300);

            $table->enum('difficulty', ['easy', 'medium', 'hard'])
                ->default('easy');

            $table->string('slug', 300);

            $table->text('paragraphs');
            $table->text('notes')->nullable();

            $table->string('pdf_ingredients');

            $table->string('sub_heading_1');
            $table->string('sub_heading_2');

            $table->string('featured_image')->nullable();
            $table->string('thumb')->nullable();

            $table->unsignedInteger('viewsCount')->default(0);
            $table->unsignedInteger('likesCount')->default(0);

            $table->enum('status', ['draft', 'published'])
                ->default('draft');

            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('recipes');
    }
};
