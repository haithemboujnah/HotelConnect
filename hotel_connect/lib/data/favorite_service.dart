// lib/data/favorite_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteService {
  static const String _favoritesKey = 'favorites_list';

  // Map<email, List<roomId>>
  static Map<String, List<String>> _favorites = {};

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_favoritesKey);
    if (data != null) {
      final Map<String, dynamic> decoded = jsonDecode(data);
      _favorites = decoded.map(
            (key, value) => MapEntry(key, List<String>.from(value)),
      );
    }
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(_favorites);
    await prefs.setString(_favoritesKey, encoded);
  }

  // Vérifier si une chambre est en favori
  static bool isFavorite(String email, String roomId) {
    return _favorites[email]?.contains(roomId) ?? false;
  }

  // Ajouter ou retirer un favori (toggle)
  static Future<bool> toggleFavorite(String email, String roomId) async {
    _favorites.putIfAbsent(email, () => []);

    if (_favorites[email]!.contains(roomId)) {
      _favorites[email]!.remove(roomId);
      await _save();
      return false; // Retiré
    } else {
      _favorites[email]!.add(roomId);
      await _save();
      return true; // Ajouté
    }
  }

  // Récupérer la liste des IDs favoris
  static List<String> getUserFavorites(String email) {
    return _favorites[email] ?? [];
  }

  // Compter les favoris
  static int getFavoritesCount(String email) {
    return _favorites[email]?.length ?? 0;
  }
}