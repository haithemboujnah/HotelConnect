// lib/widgets/profile_drawer.dart
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/auth_service.dart';
import '../data/loyalty_service.dart';
import '../data/favorite_service.dart';
import '../screens/login_screen.dart';
import '../screens/history_screen.dart';
import '../data/theme_service.dart';
import '../screens/profile_screen.dart';

class ProfileDrawer extends StatelessWidget {
  final int currentIndex;
  final Function(int) onNavigate;

  const ProfileDrawer({
    super.key,
    required this.currentIndex,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    final email = user?.email ?? '';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Drawer(
      backgroundColor: isDark ? const Color(0xFF0F2027) : Colors.white,
      child: Column(
        children: [
          // --- EN-TÊTE DU PROFIL (reste sombre dans les deux modes) ---
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF203A43), Color(0xFF2C5364)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FadeInDown(
                  duration: const Duration(milliseconds: 600),
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.amber,
                    child: Text(
                      user?.name.isNotEmpty == true
                          ? user!.name.substring(0, 1).toUpperCase()
                          : 'C',
                      style: GoogleFonts.poppins(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FadeInLeft(
                  duration: const Duration(milliseconds: 700),
                  child: Text(
                    user?.name ?? 'Client',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                FadeInLeft(
                  duration: const Duration(milliseconds: 800),
                  child: Text(
                    user?.email ?? 'client@hotel.com',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // --- CARTE DE FIDÉLITÉ ---
          FadeInUp(
            duration: const Duration(milliseconds: 900),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.amber.withOpacity(0.2),
                    Colors.orange.withOpacity(0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.amber.withOpacity(0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.stars, color: Colors.amber, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        "Programme Fidélité",
                        style: GoogleFonts.poppins(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "${LoyaltyService.getPoints(email)} points",
                    style: GoogleFonts.poppins(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Soit ${LoyaltyService.getMaxDiscount(email).toStringAsFixed(0)} DT de réduction",
                    style: GoogleFonts.poppins(
                      color: isDark ? Colors.white70 : Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // --- COMPTEUR DE FAVORIS ---
          FadeInUp(
            duration: const Duration(milliseconds: 1000),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.favorite, color: Colors.redAccent, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    "${FavoriteService.getFavoritesCount(email)} chambre(s) en favoris",
                    style: GoogleFonts.poppins(
                      color: isDark ? Colors.white70 : Colors.black54,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // --- SWITCH MODE SOMBRE/CLAIR ---
          FadeInUp(
            duration: const Duration(milliseconds: 1100),
            child: AnimatedBuilder(
              animation: themeService,
              builder: (context, child) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      themeService.isDarkMode ? "Mode Sombre" : "Mode Clair",
                      style: GoogleFonts.poppins(
                        color: isDark ? Colors.white70 : Colors.black54,
                        fontSize: 14,
                      ),
                    ),
                    secondary: Icon(
                      themeService.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                      color: Colors.amber,
                    ),
                    value: themeService.isDarkMode,
                    activeColor: Colors.amber,
                    onChanged: (value) {
                      themeService.toggleTheme();
                    },
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          // --- BOUTONS DE NAVIGATION ---
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildNavItem(
                  context: context,
                  icon: Icons.bed,
                  title: 'Chambres',
                  index: 0,
                  onTap: () {
                    onNavigate(0);
                    Navigator.pop(context);
                  },
                ),
                _buildNavItem(
                  context: context,
                  icon: Icons.room_service,
                  title: 'Services',
                  index: 1,
                  onTap: () {
                    onNavigate(1);
                    Navigator.pop(context);
                  },
                ),
                _buildNavItem(
                  context: context,
                  icon: Icons.receipt_long,
                  title: 'Facture & Réclamations',
                  index: 2,
                  onTap: () {
                    onNavigate(2);
                    Navigator.pop(context);
                  },
                ),
                _buildNavItem(
                  context: context,
                  icon: Icons.history,
                  title: 'Mon Historique',
                  index: -1,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HistoryScreen(),
                      ),
                    );
                  },
                ),
                _buildNavItem(
                  context: context,
                  icon: Icons.person,
                  title: 'Mon Profil',
                  index: -2,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfileScreen(),
                      ),
                    );
                  },
                ),
                Divider(
                  color: isDark ? Colors.white24 : Colors.black12,
                  height: 30,
                ),
                _buildInfoTile(
                  context: context,
                  icon: Icons.hotel,
                  title: 'Hôtel Sahara Beach',
                  subtitle: 'Sousse, Tunisie',
                ),
                _buildInfoTile(
                  context: context,
                  icon: Icons.star,
                  title: 'Client Fidèle',
                  subtitle: 'Membre depuis 2026',
                ),
              ],
            ),
          ),

          // --- BOUTON DÉCONNEXION ---
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await AuthService.logout();
                  if (!context.mounted) return;
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                  );
                },
                icon: const Icon(Icons.logout),
                label: const Text("Se déconnecter"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent.withOpacity(0.2),
                  foregroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Colors.redAccent),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget pour un item de navigation
  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required int index,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = currentIndex == index && index >= 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? Colors.amber.withOpacity(0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isSelected
            ? Border.all(color: Colors.amber.withOpacity(0.5))
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          leading: Icon(
            icon,
            color: isSelected
                ? Colors.amber
                : (isDark ? Colors.white70 : Colors.black54),
          ),
          title: Text(
            title,
            style: GoogleFonts.poppins(
              color: isSelected
                  ? Colors.amber
                  : (isDark ? Colors.white : Colors.black87),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  // Widget pour un item d'information (non cliquable)
  Widget _buildInfoTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      leading: Icon(icon, color: isDark ? Colors.white38 : Colors.black26),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          color: isDark ? Colors.white70 : Colors.black54,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.poppins(
          color: isDark ? Colors.white38 : Colors.black38,
          fontSize: 12,
        ),
      ),
    );
  }
}