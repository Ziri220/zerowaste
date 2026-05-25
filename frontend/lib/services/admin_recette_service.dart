// lib/services/admin_recette_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AdminRecetteService {
  static const String _base = 'https://hurry-unbend-eradicate.ngrok-free.dev/api/admin';

  Future<String?> get _token async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('admin_token');
  }

  // Sauvegarde le token admin après login
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('admin_token', token);
  }

  // POST /api/admin/login
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('https://hurry-unbend-eradicate.ngrok-free.dev/api/admin/login'),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Identifiants admin invalides');
  }

  // POST /api/admin/recettes  (multipart pour l'image)
  Future<Map<String, dynamic>> createRecette({
    required String nom,
    required String description,
    required String niveauDifficulte,
    required int tempsPreparation,
    int? tempsCuisson,
    String? origineCulinaires,
    required List<String> instructions,
    required List<Map<String, dynamic>> ingredients, // [{id, quantite}]
    File? image,
  }) async {
    final token = await _token;
    final uri   = Uri.parse('$_base/recettes');
    final req   = http.MultipartRequest('POST', uri);

    req.headers['Authorization'] = 'Bearer $token';
    req.headers['Accept']        = 'application/json';

    req.fields['nom']              = nom;
    req.fields['description']      = description;
    req.fields['niveauDifficulte'] = niveauDifficulte;
    req.fields['tempsPreparation'] = tempsPreparation.toString();
    if (tempsCuisson != null) req.fields['tempsCuisson'] = tempsCuisson.toString();
    if (origineCulinaires != null) req.fields['origineCulinaires'] = origineCulinaires;

    for (int i = 0; i < instructions.length; i++) {
      req.fields['instructions[$i]'] = instructions[i];
    }
    for (int i = 0; i < ingredients.length; i++) {
      req.fields['ingredients[$i][id]']       = ingredients[i]['id'].toString();
      req.fields['ingredients[$i][quantite]'] = ingredients[i]['quantite'];
    }

    if (image != null) {
      req.files.add(await http.MultipartFile.fromPath('image', image.path));
    }

    final streamed = await req.send();
    final body     = await streamed.stream.bytesToString();

    if (streamed.statusCode == 201) return jsonDecode(body);
    throw Exception('Erreur création recette: ${streamed.statusCode}\n$body');
  }
}