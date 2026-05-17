<?php
// database/migrations/xxxx_add_api_token_to_administrateurs_table.php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('administrateurs', function (Blueprint $table) {
            $table->string('api_token', 80)
                  ->unique()
                  ->nullable()
                  ->after('password');
        });
    }

    public function down(): void
    {
        Schema::table('administrateurs', function (Blueprint $table) {
            $table->dropColumn('api_token');
        });
    }
};