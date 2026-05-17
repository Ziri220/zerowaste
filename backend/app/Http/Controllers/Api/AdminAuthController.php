<?php
// app/Http/Controllers/Api/AdminAuthController.php
namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use App\Models\Administrateur;

class AdminAuthController extends Controller
{
    // POST /api/admin/login
    public function login(Request $request)
    {
        $request->validate([
            'email'    => 'required|email',
            'password' => 'required|string',
        ]);

        $admin = Administrateur::where('email', $request->email)->first();

        if (!$admin || !Hash::check($request->password, $admin->password)) {
            return response()->json(['message' => 'Identifiants invalides'], 401);
        }

        // Génère un nouveau token à chaque login
        $token = Administrateur::generateToken();
        $admin->update(['api_token' => $token]);

        return response()->json([
            'message'    => 'Connecté en tant qu\'administrateur',
            'admin_token' => $token,
            'admin'      => ['id' => $admin->id, 'nom' => $admin->nom, 'email' => $admin->email],
        ]);
    }
}