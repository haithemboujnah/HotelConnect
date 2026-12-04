// lib/screens/qr_screen.dart
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/reservation.dart';
import '../data/mock_data.dart';

class QrScreen extends StatelessWidget {
  final Reservation reservation;

  const QrScreen({super.key, required this.reservation});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Trouver la chambre associée
    final room = MockData.rooms.firstWhere(
          (r) => r.id == reservation.roomId,
      orElse: () => MockData.rooms.first,
    );

    // 🧠 Données encodées dans le QR Code
    // Format : HOTEL|ROOM|CHECKIN|CHECKOUT|ID
    final qrData = "HOTEL_SAHARA|"
        "CHAMBRE_${room.number}|"
        "${reservation.checkIn.toIso8601String()}|"
        "${reservation.checkOut.toIso8601String()}|"
        "${reservation.id}";

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: const Color(0xFF203A43),
        title: Text(
          "Ma Clé de Chambre",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // --- TITRE ---
              FadeInDown(
                child: Icon(
                  Icons.qr_code_2,
                  size: 60,
                  color: Colors.amber,
                ),
              ),
              const SizedBox(height: 16),
              FadeInDown(
                duration: const Duration(milliseconds: 800),
                child: Text(
                  "Présentez ce QR Code à la réception",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // --- CARTE QR CODE ---
              FadeInUp(
                duration: const Duration(milliseconds: 1000),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white, // Toujours blanc pour le QR
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.amber.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: QrImageView(
                    data: qrData,
                    version: QrVersions.auto,
                    size: 250,
                    backgroundColor: Colors.white,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: Color(0xFF203A43),
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: Color(0xFF203A43),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // --- DÉTAILS DE LA RÉSERVATION ---
              FadeInUp(
                duration: const Duration(milliseconds: 1200),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF203A43) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.amber.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Détails de la réservation",
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        Icons.meeting_room,
                        "Chambre",
                        "${room.number} (${room.type})",
                        isDark,
                      ),
                      _buildInfoRow(
                        Icons.login,
                        "Arrivée",
                        "${reservation.checkIn.day}/${reservation.checkIn.month}/${reservation.checkIn.year}",
                        isDark,
                      ),
                      _buildInfoRow(
                        Icons.logout,
                        "Départ",
                        "${reservation.checkOut.day}/${reservation.checkOut.month}/${reservation.checkOut.year}",
                        isDark,
                      ),
                      _buildInfoRow(
                        Icons.receipt_long,
                        "Total",
                        "${reservation.totalPrice.toStringAsFixed(0)} DT",
                        isDark,
                      ),
                      _buildInfoRow(
                        Icons.confirmation_number,
                        "N° Réservation",
                        "#${reservation.id.substring(reservation.id.length - 6)}",
                        isDark,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // --- MESSAGE D'INFORMATION ---
              FadeInUp(
                duration: const Duration(milliseconds: 1400),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber.withOpacity(0.5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.amber, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Ce QR Code est votre clé virtuelle. Gardez-le précieusement.",
                          style: TextStyle(
                            color: isDark ? Colors.white70 : Colors.black54,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.amber, size: 20),
          const SizedBox(width: 12),
          Text(
            "$label : ",
            style: TextStyle(
              color: isDark ? Colors.white70 : Colors.black54,
              fontSize: 13,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}