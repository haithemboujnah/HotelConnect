// lib/main.dart
import 'package:flutter/material.dart';
import 'data/auth_service.dart';
import 'data/complaint_service.dart';
import 'data/reservation_service.dart';
import 'data/service_booking_service.dart';
import 'data/loyalty_service.dart';
import 'data/favorite_service.dart';
import 'data/review_service.dart';
import 'data/theme_service.dart';
import 'theme/app_themes.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart'; // 🆕

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AuthService.init();
  await ReservationService.init();
  await ServiceBookingService.init();
  await ComplaintService.init();
  await LoyaltyService.init();
  await FavoriteService.init();
  await ReviewService.init();
  await themeService.init();

  runApp(const HotelConnectApp());
}

class HotelConnectApp extends StatelessWidget {
  const HotelConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: themeService,
      builder: (context, child) {
        return MaterialApp(
          title: 'HotelConnect',
          debugShowCheckedModeBanner: false,
          theme: AppThemes.lightTheme,
          darkTheme: AppThemes.darkTheme,
          themeMode: themeService.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          // 🆕 Choisir l'écran initial selon la session
          home: AuthService.currentUser != null
              ? const HomeScreen()
              : const LoginScreen(),
        );
      },
    );
  }
}