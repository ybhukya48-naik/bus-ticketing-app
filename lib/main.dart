import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:bus_ticketing_app/l10n/app_localizations.dart';
import 'package:bus_ticketing_app/login_page.dart';
import 'package:bus_ticketing_app/signup_page.dart';
import 'package:bus_ticketing_app/forgot_password_page.dart';
import 'package:bus_ticketing_app/home_screen.dart';
import 'package:bus_ticketing_app/booking_screen.dart';
import 'package:bus_ticketing_app/map_screen.dart';
import 'package:bus_ticketing_app/booking_history_screen.dart';
import 'package:bus_ticketing_app/user_profile_screen.dart';
import 'package:bus_ticketing_app/payment_screen.dart';
import 'package:bus_ticketing_app/live_tracking_screen.dart';
import 'package:bus_ticketing_app/chat_support_screen.dart';
import 'package:bus_ticketing_app/wallet_screen.dart';
import 'package:bus_ticketing_app/offers_screen.dart';
import 'package:bus_ticketing_app/safety_screen.dart';
import 'package:bus_ticketing_app/ticket_screen.dart';
import 'package:bus_ticketing_app/bus_tracker_screen.dart';
import 'package:bus_ticketing_app/parcel_booking_screen.dart';
import 'package:bus_ticketing_app/models/bus.dart';
import 'package:bus_ticketing_app/services/auth_service.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter/foundation.dart';

import 'package:bus_ticketing_app/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Notification Service
  await NotificationService().init();
  
  // Start warming up the backend early
  AuthService().warmup();
  
  try {
    Stripe.publishableKey = 'pk_test_TYu3EQhXgYy01sF23456789';
    if (kIsWeb) {
      await Stripe.instance.applySettings();
    }
  } catch (e) {
    debugPrint('Stripe initialization failed: $e');
  }
  
  // Register the maps script for Flutter Web
  if (kIsWeb) {
    // We are using flutter_map for web to avoid Google Maps dependency issues.
    // The MapScreen is redirected to LiveTrackingScreen which uses flutter_map.
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bus Ticketing System',
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'), // English
        Locale('es'), // Spanish
      ],
      themeMode: ThemeMode.system, // Automatically switch based on system settings
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6200EE), // Premium Purple
          primary: const Color(0xFF6200EE),
          secondary: const Color(0xFF03DAC6), // Teal Accent
          surface: Colors.white,
          onPrimary: Colors.white,
          onSecondary: Colors.black,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Color(0xFF1D1B20),
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Color(0xFF1D1B20),
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(color: Color(0xFF1D1B20)),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F9FE),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: Colors.grey.shade100, width: 1),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6200EE),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 0,
            textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          prefixIconColor: const Color(0xFF6200EE),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF6200EE), width: 1.5),
          ),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1D1B20),
            letterSpacing: -0.5,
          ),
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1D1B20),
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            color: Color(0xFF49454F),
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFBB86FC), // Lighter purple for dark mode
          primary: const Color(0xFFBB86FC),
          secondary: const Color(0xFF03DAC6),
          surface: const Color(0xFF121212),
          onPrimary: Colors.black,
          onSecondary: Colors.black,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
        scaffoldBackgroundColor: const Color(0xFF000000),
        cardTheme: CardThemeData(
          elevation: 0,
          color: const Color(0xFF1E1E1E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.05), width: 1),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFBB86FC),
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 0,
            textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1E1E1E),
          hintStyle: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          prefixIconColor: const Color(0xFFBB86FC),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFBB86FC), width: 1.5),
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginPage(),
        '/signup': (context) => const SignupPage(),
        '/forgot_password': (context) => const ForgotPasswordPage(),
        '/home': (context) => const HomeScreen(),
        '/booking': (context) => const BookingScreen(),
        '/map': (context) => const MapScreen(),
        '/bookingHistory': (context) => const BookingHistoryScreen(),
        '/userProfile': (context) => const UserProfileScreen(),
        '/chat': (context) => const ChatSupportScreen(),
        '/wallet': (context) => const WalletScreen(),
        '/offers': (context) => const OffersScreen(),
        '/safety': (context) => const SafetyScreen(),
        '/tracker': (context) => const BusTrackerScreen(),
        '/parcelBooking': (context) => const ParcelBookingScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/payment') {
          final args = settings.arguments as Map<String, dynamic>?;
          return MaterialPageRoute(
            builder: (context) => PaymentScreen(
              bookingId: args?['bookingId'] ?? 'test_id',
              amount: args?['amount'] ?? 0.0,
              bus: args?['bus'],
              selectedSeats: args?['selectedSeats'],
              date: args?['date'],
            ),
          );
        }
        if (settings.name == '/ticket') {
          final args = settings.arguments as Map<String, dynamic>?;
          return MaterialPageRoute(
            builder: (context) => TicketScreen(
              bookingId: args?['bookingId'] ?? 'test_id',
              bus: args!['bus'],
              selectedSeats: args['selectedSeats'],
              date: args['date'],
              totalAmount: args['totalAmount'],
            ),
          );
        }
        if (settings.name == '/tracking') {
          final bus = settings.arguments as Bus;
          return MaterialPageRoute(
            builder: (context) => LiveTrackingScreen(bus: bus),
          );
        }
        return null;
      },
    );
  }
}
