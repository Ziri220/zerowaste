<?php
// database/seeders/AdminSeeder.php
namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use App\Models\Administrateur;

class AdminSeeder extends Seeder
{
    public function run(): void
    {
        Administrateur::updateOrCreate(
            ['email' => 'admin@zerowaste.ma'],
            [
                'nom'       => 'Admin ZeroWaste',
                'password'  => Hash::make('Admin@1234'),
                'api_token' => null, // sera généré au premier login
            ]
        );

        $this->command->info('✅ Admin créé : admin@zerowaste.ma / Admin@1234');
    }
}