// TODO Implement this library.
/// Service d'authentification - Frontend uniquement
/// La logique réelle sera traitée par le backend
///
/// Ce service prépare les données pour être envoyées au backend
/// et gère la réponse du serveur.

class AuthService {
  // URL du backend (à configurer selon votre serveur)
  static const String baseUrl = 'https://votre-backend.com/api';

  /// Connecter l'utilisateur
  ///
  /// Paramètres:
  ///   - email: L'email de l'utilisateur
  ///   - password: Le mot de passe de l'utilisateur
  ///
  /// Retour:
  ///   - Map avec les données de réponse du serveur
  ///
  /// Exemple d'utilisation:
  ///   try {
  ///     final response = await AuthService.login('user@email.com', 'password123');
  ///     print(response['token']); // Token JWT du serveur
  ///   } catch (e) {
  ///     print('Erreur: $e');
  ///   }
  static Future<Map<String, dynamic>> login(
      String email,
      String password,
      ) async {
    try {
      // ⭐ POUR LE MOMENT: Simule une réponse du serveur
      // À REMPLACER par un appel HTTP réel au backend

      // Validation basique
      if (email.isEmpty || password.isEmpty) {
        throw Exception('Email et mot de passe requis');
      }

      if (!email.contains('@')) {
        throw Exception('Email invalide');
      }

      if (password.length < 6) {
        throw Exception('Mot de passe trop court');
      }

      // ⭐ SIMULATION: Attendre 2 secondes (comme si le serveur répond)
      await Future.delayed(const Duration(seconds: 2));

      // ⭐ SIMULATION: Réponse du serveur
      // À REMPLACER par la vraie réponse du backend
      return {
        'success': true,
        'message': 'Connexion réussie',
        'token': 'jwt_token_exemple_12345',
        'user': {
          'id': '1',
          'email': email,
          'name': 'Utilisateur',
        },
      };

      // ⭐ EXEMPLE: Appel HTTP réel (à décommenter quand le backend est prêt)
      /*
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erreur de connexion: ${response.statusCode}');
      }
      */
    } catch (e) {
      throw Exception('Erreur d\'authentification: $e');
    }
  }

  /// Enregistrer un nouvel utilisateur
  static Future<Map<String, dynamic>> register(
      String email,
      String password,
      String name,
      ) async {
    try {
      if (email.isEmpty || password.isEmpty || name.isEmpty) {
        throw Exception('Tous les champs sont requis');
      }

      await Future.delayed(const Duration(seconds: 2));

      return {
        'success': true,
        'message': 'Inscription réussie',
        'token': 'jwt_token_exemple_12345',
        'user': {
          'id': '1',
          'email': email,
          'name': name,
        },
      };
    } catch (e) {
      throw Exception('Erreur d\'inscription: $e');
    }
  }

  /// Réinitialiser le mot de passe
  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      if (email.isEmpty) {
        throw Exception('Email requis');
      }

      await Future.delayed(const Duration(seconds: 2));

      return {
        'success': true,
        'message': 'Email de réinitialisation envoyé',
      };
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  /// Déconnecter l'utilisateur
  static Future<void> logout() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      // À implémenter: appel au backend pour invalider le token
    } catch (e) {
      throw Exception('Erreur de déconnexion: $e');
    }
  }
}
