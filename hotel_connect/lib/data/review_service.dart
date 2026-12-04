// lib/data/review_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/review.dart';

class ReviewService {
  static const String _reviewsKey = 'reviews_list';
  static List<Review> _reviews = [];

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_reviewsKey);
    if (data != null) {
      final List<dynamic> decoded = jsonDecode(data);
      _reviews = decoded.map((json) => Review.fromJson(json)).toList();
    }
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(_reviews.map((r) => r.toJson()).toList());
    await prefs.setString(_reviewsKey, encoded);
  }

  // 🧠 RÈGLE MÉTIER : Calcul de la moyenne
  static double getAverageRating(String roomId) {
    final roomReviews = _reviews.where((r) => r.roomId == roomId).toList();
    if (roomReviews.isEmpty) return 0.0;
    final sum = roomReviews.fold(0, (acc, r) => acc + r.rating);
    return sum / roomReviews.length;
  }

  static int getReviewCount(String roomId) {
    return _reviews.where((r) => r.roomId == roomId).length;
  }

  static List<Review> getRoomReviews(String roomId) {
    return _reviews.where((r) => r.roomId == roomId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  static bool hasUserReviewed(String roomId, String userEmail) {
    return _reviews.any((r) => r.roomId == roomId && r.userEmail == userEmail);
  }

  // Ajouter un avis avec validation
  static Future<String?> addReview({
    required String roomId,
    required String userEmail,
    required String userName,
    required int rating,
    required String comment,
  }) async {
    // Validation 1 : note valide
    if (rating < 1 || rating > 5) {
      return "La note doit être entre 1 et 5 étoiles.";
    }

    // Validation 2 : commentaire trop long
    if (comment.length > 300) {
      return "Le commentaire ne peut pas dépasser 300 caractères.";
    }

    // Validation 3 : doublon
    if (hasUserReviewed(roomId, userEmail)) {
      return "Vous avez déjà donné votre avis sur cette chambre.";
    }

    final newReview = Review(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      roomId: roomId,
      userEmail: userEmail,
      userName: userName,
      rating: rating,
      comment: comment.trim(),
      date: DateTime.now(),
    );

    _reviews.add(newReview);
    await _save();
    return null;
  }

  // Supprimer un avis (par son auteur uniquement)
  static Future<String?> deleteReview(String reviewId, String userEmail) async {
    final index = _reviews.indexWhere((r) => r.id == reviewId);
    if (index == -1) return "Avis introuvable.";
    if (_reviews[index].userEmail != userEmail) {
      return "Vous ne pouvez supprimer que vos propres avis.";
    }
    _reviews.removeAt(index);
    await _save();
    return null;
  }
}