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
        Schema::table('recipes', function (Blueprint $table) {
            $table->index('slug');
            $table->index('status');
            $table->index('created_at');
        });

        Schema::table('comments', function (Blueprint $table) {
            $table->index('status');
            $table->index('created_at');
        });

        Schema::table('recipe_steps', function (Blueprint $table) {
            $table->index(['recipe_id', 'step_number']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('tables', function (Blueprint $table) {
            //
        });
    }
};
