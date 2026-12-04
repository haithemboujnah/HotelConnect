// lib/screens/rooms_screen.dart
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hotel_connect/screens/reviews_screen.dart';
import '../data/mock_data.dart';
import '../data/auth_service.dart';
import '../data/reservation_service.dart';
import '../data/loyalty_service.dart';
import '../data/favorite_service.dart';
import '../data/review_service.dart';
import '../models/models.dart';

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key});

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  String _selectedType = 'Tous';
  double _maxPrice = 300.0;
  bool _showOnlyFavorites = false;

  final List<String> _types = ['Tous', 'Simple', 'Double', 'Suite','Deluxe'];

  List<Room> get _filteredRooms {
    final email = AuthService.currentUser!.email;
    final favorites = FavoriteService.getUserFavorites(email);

    return MockData.rooms.where((room) {
      final matchType = _selectedType == 'Tous' || room.type == _selectedType;
      final matchPrice = room.pricePerNight <= _maxPrice;
      final matchFavorite = !_showOnlyFavorites || favorites.contains(room.id);
      return matchType && matchPrice && matchFavorite;
    }).toList();
  }

  void _toggleFavorite(Room room) async {
    final email = AuthService.currentUser!.email;
    final isNowFavorite = await FavoriteService.toggleFavorite(email, room.id);

    setState(() {});

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isNowFavorite
              ? "❤️ Chambre ${room.number} ajoutée aux favoris"
              : "💔 Chambre ${room.number} retirée des favoris",
        ),
        backgroundColor: isNowFavorite ? Colors.green : Colors.grey,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          _buildFilterSection(isDark),
          Expanded(
            child: _filteredRooms.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 80,
                      color: isDark ? Colors.white24 : Colors.black26),
                  const SizedBox(height: 16),
                  Text(
                    "Aucune chambre ne correspond aux critères.",
                    style: TextStyle(
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filteredRooms.length,
              itemBuilder: (context, index) {
                final room = _filteredRooms[index];
                return FadeInUp(
                  key: ValueKey('${room.id}_$_selectedType$_maxPrice$_showOnlyFavorites'),
                  duration: Duration(milliseconds: 300 + (index * 100)),
                  child: _buildRoomCard(room, isDark),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection(bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      color: isDark ? const Color(0xFF203A43) : Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _types.map((type) {
                final isSelected = _selectedType == type;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(type),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedType = type),
                    selectedColor: Colors.amber,
                    backgroundColor: isDark ? Colors.white10 : Colors.grey.shade200,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? Colors.black
                          : (isDark ? Colors.white70 : Colors.black87),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              FilterChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _showOnlyFavorites ? Icons.favorite : Icons.favorite_border,
                      size: 16,
                      color: _showOnlyFavorites ? Colors.black : Colors.redAccent,
                    ),
                    const SizedBox(width: 4),
                    Text("Mes favoris"),
                  ],
                ),
                selected: _showOnlyFavorites,
                onSelected: (value) => setState(() => _showOnlyFavorites = value),
                selectedColor: Colors.amber,
                backgroundColor: isDark ? Colors.white10 : Colors.grey.shade200,
                labelStyle: TextStyle(
                  color: _showOnlyFavorites
                      ? Colors.black
                      : (isDark ? Colors.white70 : Colors.black87),
                  fontWeight: _showOnlyFavorites ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              Text(
                "Prix max : ${_maxPrice.toStringAsFixed(0)} DT",
                style: GoogleFonts.poppins(
                  color: Colors.amber,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Expanded(
                child: Slider(
                  value: _maxPrice,
                  min: 50,
                  max: 300,
                  divisions: 5,
                  activeColor: Colors.amber,
                  inactiveColor: isDark ? Colors.white24 : Colors.grey.shade300,
                  label: "${_maxPrice.toStringAsFixed(0)} DT",
                  onChanged: (value) => setState(() => _maxPrice = value),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoomCard(Room room, bool isDark) {
    final email = AuthService.currentUser!.email;
    final isFavorite = FavoriteService.isFavorite(email, room.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: isDark ? const Color(0xFF203A43) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Chambre ${room.number}",
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite
                            ? Colors.redAccent
                            : (isDark ? Colors.white54 : Colors.black38),
                      ),
                      onPressed: () => _toggleFavorite(room),
                      tooltip: isFavorite ? "Retirer des favoris" : "Ajouter aux favoris",
                    ),
                    Icon(
                      room.type == 'Suite' ? Icons.king_bed : Icons.bed,
                      color: Colors.amber,
                      size: 30,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              room.type,
              style: GoogleFonts.poppins(
                color: isDark ? Colors.white70 : Colors.black87,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "${room.pricePerNight.toStringAsFixed(0)} DT / nuit",
              style: GoogleFonts.poppins(
                color: isDark ? Colors.white : Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _showReservationDialog(room),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  "Réserver",
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.black),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // 🆕 Ligne des avis
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 18),
                const SizedBox(width: 4),
                Text(
                  ReviewService.getReviewCount(room.id) > 0
                      ? "${ReviewService.getAverageRating(room.id).toStringAsFixed(1)} (${ReviewService.getReviewCount(room.id)} avis)"
                      : "Aucun avis",
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black54,
                    fontSize: 13,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReviewsScreen(room: room),
                      ),
                    ).then((_) => setState(() {})); // Rafraîchir au retour
                  },
                  icon: const Icon(Icons.reviews, size: 16),
                  label: const Text("Voir les avis"),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.amber,
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showReservationDialog(Room room) async {
    final DateTime? checkIn = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: "Date d'arrivée",
    );
    if (checkIn == null) return;

    final DateTime? checkOut = await showDatePicker(
      context: context,
      initialDate: checkIn.add(const Duration(days: 1)),
      firstDate: checkIn.add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: "Date de départ",
    );
    if (checkOut == null) return;

    final email = AuthService.currentUser!.email;
    final points = LoyaltyService.getPoints(email);
    final maxDiscount = LoyaltyService.getMaxDiscount(email);

    final nights = checkOut.difference(checkIn).inDays;
    final subtotal = nights * room.pricePerNight;

    double finalDiscount = 0.0;

    if (maxDiscount > 0) {
      if (!mounted) return;
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final usePoints = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF203A43) : Colors.white,
          title: const Text("Utiliser mes points ?", style: TextStyle(color: Colors.amber)),
          content: Text(
            "Vous avez $points points.\n"
                "Réduction possible : ${maxDiscount.toStringAsFixed(0)} DT.\n\n"
                "Total sans réduction : ${subtotal.toStringAsFixed(0)} DT\n"
                "Total avec réduction : ${(subtotal - maxDiscount).toStringAsFixed(0)} DT",
            style: TextStyle(color: isDark ? Colors.white70 : Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text("Non merci",
                  style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
              child: const Text("Oui, utiliser", style: TextStyle(color: Colors.black)),
            ),
          ],
        ),
      );

      if (usePoints == true) {
        final redeemed = await LoyaltyService.redeemPoints(email, maxDiscount);
        finalDiscount = redeemed ?? 0.0;
      }
    }

    final error = await ReservationService.createReservation(
      roomId: room.id,
      userEmail: email,
      checkIn: checkIn,
      checkOut: checkOut,
      pricePerNight: room.pricePerNight,
      discount: finalDiscount,
    );

    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.redAccent),
      );
    } else {
      final totalAfterDiscount = subtotal - finalDiscount;
      final String message = finalDiscount > 0
          ? "✅ Réservé ! Total : ${totalAfterDiscount.toStringAsFixed(0)} DT (réduction de ${finalDiscount.toStringAsFixed(0)} DT appliquée)"
          : "✅ Réservé ! Total : ${totalAfterDiscount.toStringAsFixed(0)} DT pour $nights nuit(s).";

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.green),
      );
    }
  }
}