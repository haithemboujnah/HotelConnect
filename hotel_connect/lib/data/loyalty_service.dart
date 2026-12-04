// lib/data/loyalty_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/loyalty.dart';

class LoyaltyService {
  static const String _loyaltyKey = 'loyalty_accounts';
  static List<LoyaltyAccount> _accounts = [];

  // 🧠 RÈGLES MÉTIER (constantes)
  static const int pointsPerDinar = 1;           // 1 DT = 1 point
  static const int pointsForDiscount = 100;      // 100 points...
  static const double discountValue = 10.0;      // ... = 10 DT

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_loyaltyKey);
    if (data != null) {
      final List<dynamic> decoded = jsonDecode(data);
      _accounts = decoded.map((json) => LoyaltyAccount.fromJson(json)).toList();
    }
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(_accounts.map((a) => a.toJson()).toList());
    await prefs.setString(_loyaltyKey, encoded);
  }

  // Récupérer ou créer un compte pour un utilisateur
  static LoyaltyAccount _getOrCreateAccount(String email) {
    var account = _accounts.where((a) => a.userEmail == email).firstOrNull;
    if (account == null) {
      account = LoyaltyAccount(userEmail: email, points: 0);
      _accounts.add(account);
    }
    return account;
  }

  // Récupérer les points d'un utilisateur
  static int getPoints(String email) {
    return _getOrCreateAccount(email).points;
  }

  // 🆕 Ajouter des points (appelé après un achat)
  static Future<void> addPoints(String email, double amountSpent) async {
    final account = _getOrCreateAccount(email);
    final earnedPoints = (amountSpent * pointsPerDinar).floor();
    account.points += earnedPoints;
    await _save();
  }

  // 🆕 Calculer la réduction possible selon les points
  static double getMaxDiscount(String email) {
    final points = getPoints(email);
    final possibleDiscounts = points ~/ pointsForDiscount;
    return possibleDiscounts * discountValue;
  }

  // 🆕 Utiliser des points pour une réduction
  // Retourne la réduction appliquée, ou null si erreur
  static Future<double?> redeemPoints(String email, double maxDiscount) async {
    final account = _getOrCreateAccount(email);
    final points = account.points;

    // Calculer combien de paliers on peut utiliser
    final availablePaliers = points ~/ pointsForDiscount;
    if (availablePaliers == 0) {
      return null; // Pas assez de points
    }

    // Calculer le nombre de paliers nécessaires pour couvrir maxDiscount
    final neededPaliers = (maxDiscount / discountValue).ceil();
    final usedPaliers = neededPaliers > availablePaliers ? availablePaliers : neededPaliers;

    // Appliquer la réduction
    final discount = usedPaliers * discountValue;
    account.points -= usedPaliers * pointsForDiscount;
    await _save();
    return discount;
  }

  // Afficher l'historique (optionnel pour enrichir)
  static Map<String, dynamic> getStats(String email) {
    final points = getPoints(email);
    return {
      'points': points,
      'discountValue': (points ~/ pointsForDiscount) * discountValue,
      'nextTierIn': pointsForDiscount - (points % pointsForDiscount),
    };
  }

  static Future<void> removePoints(String email, double amountRefunded) async {
    final account = _getOrCreateAccount(email);
    final pointsToRemove = (amountRefunded * pointsPerDinar).floor();
    account.points -= pointsToRemove;
    if (account.points < 0) account.points = 0; // Sécurité
    await _save();
  }
}