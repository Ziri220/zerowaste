<?php
// app/Http/Middleware/IsAdmin.php
namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use App\Models\Administrateur;

class IsAdmin
{
    public function handle(Request $request, Closure $next)
    {
        // Vérifie le header Authorization: Bearer <token>
        $token = $request->bearerToken();

        if (!$token) {
            return response()->json(['message' => 'Token manquant'], 401);
        }

        // Cherche l'admin par son token (colonne api_token)
        $admin = Administrateur::where('api_token', $token)->first();

        if (!$admin) {
            return response()->json(['message' => 'Accès refusé : admin requis'], 403);
        }

        // Injecte l'admin dans la requête
        $request->merge(['admin' => $admin]);

        return $next($request);
    }
}