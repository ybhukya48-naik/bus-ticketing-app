import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/services/app_session.dart';
import 'core/services/secure_storage_service.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/bus_search_provider.dart';
import 'providers/seat_selection_provider.dart';
import 'providers/tracking_provider.dart';
import 'providers/wallet_provider.dart';
import 'services/api_service.dart';
import 'features/account/account_screen.dart';
import 'features/account/account_section_screen.dart';
import 'features/admin/admin_dashboard_screen.dart';
import 'features/admin/admin_login_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/boarding/boarding_point_selection_screen.dart';
import 'features/bookings/bookings_screen.dart';
import 'features/bus_details/bus_details_screen.dart';
import 'features/bus_list/bus_list_screen.dart';
import 'features/city_search/city_search_screen.dart';
import 'features/confirmation/booking_confirmation_screen.dart';
import 'features/help/help_screen.dart';
import 'features/home/home_shell.dart';
import 'features/intelligence/transport_intelligence_screen.dart';
import 'features/parcel/parcel_screen.dart';
import 'features/passenger/passenger_details_screen.dart';
import 'features/payment/payment_screen.dart';
import 'features/seat_selection/seat_selection_screen.dart';
import 'features/splash/splash_screen.dart';
import 'features/tracking/bus_tracking_screen.dart';
import 'features/ticket/ticket_screen.dart';
import 'features/wallet/wallet_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Allows running web/mobile demo builds before Firebase config is attached.
  }
  AppSession.userToken = await SecureStorageService.readUserToken();
  runApp(const BussApp());
}

class BussApp extends StatelessWidget {
  const BussApp({super.key});

  @override
  Widget build(BuildContext context) {
    final api = ApiService();

    CustomTransitionPage<void> pageBuilder(GoRouterState state, Widget child) {
      return CustomTransitionPage<void>(
        key: state.pageKey,
        child: child,
        transitionsBuilder: (context, animation, secondaryAnimation, c) {
          final offsetTween =
              Tween<Offset>(begin: const Offset(0.05, 0), end: Offset.zero);
          return FadeTransition(
            opacity: animation,
            child:
                SlideTransition(position: animation.drive(offsetTween), child: c),
          );
        },
      );
    }

    final router = GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(
            path: '/splash',
            pageBuilder: (_, state) =>
                pageBuilder(state, const SplashScreen())),
        GoRoute(
            path: '/login',
            pageBuilder: (_, state) => pageBuilder(state, const LoginScreen())),
        GoRoute(
            path: '/home',
            pageBuilder: (_, state) => pageBuilder(state, const HomeShell())),
        GoRoute(
          path: '/city-search',
          pageBuilder: (_, state) => pageBuilder(
              state,
              CitySearchScreen(
                  field: state.uri.queryParameters['field'] ?? 'source')),
        ),
        GoRoute(
            path: '/bus-list',
            pageBuilder: (_, state) =>
                pageBuilder(state, const BusListScreen())),
        GoRoute(
            path: '/search-results',
            pageBuilder: (_, state) =>
                pageBuilder(state, const BusListScreen())),
        GoRoute(
            path: '/bus-details',
            pageBuilder: (_, state) =>
                pageBuilder(state, const BusDetailsScreen())),
        GoRoute(
            path: '/seat-selection',
            pageBuilder: (_, state) =>
                pageBuilder(state, const SeatSelectionScreen())),
        GoRoute(
            path: '/boarding-selection',
            pageBuilder: (_, state) =>
                pageBuilder(state, const BoardingPointSelectionScreen())),
        GoRoute(
            path: '/passenger-details',
            pageBuilder: (_, state) =>
                pageBuilder(state, const PassengerDetailsScreen())),
        GoRoute(
            path: '/payment',
            pageBuilder: (_, state) =>
                pageBuilder(state, const PaymentScreen())),
        GoRoute(
            path: '/booking-confirmation',
            pageBuilder: (_, state) =>
                pageBuilder(state, const BookingConfirmationScreen())),
        GoRoute(
            path: '/confirmation',
            pageBuilder: (_, state) =>
                pageBuilder(state, const BookingConfirmationScreen())),
        GoRoute(
            path: '/bookings',
            pageBuilder: (_, state) =>
                pageBuilder(state, const BookingsScreen())),
        GoRoute(
            path: '/wallet',
            pageBuilder: (_, state) =>
                pageBuilder(state, const WalletScreen())),
        GoRoute(
            path: '/parcel',
            pageBuilder: (_, state) =>
                pageBuilder(state, const ParcelScreen())),
        GoRoute(
            path: '/help',
            pageBuilder: (_, state) => pageBuilder(state, const HelpScreen())),
        GoRoute(
          path: '/transport-intelligence',
          pageBuilder: (_, state) =>
            pageBuilder(state, const TransportIntelligenceScreen())),
        GoRoute(
            path: '/account',
            pageBuilder: (_, state) =>
                pageBuilder(state, const AccountScreen())),
        GoRoute(
          path: '/admin-login',
          pageBuilder: (_, state) =>
            pageBuilder(state, const AdminLoginScreen())),
        GoRoute(
          path: '/admin-dashboard',
          pageBuilder: (_, state) =>
            pageBuilder(state, const AdminDashboardScreen())),
        GoRoute(
          path: '/account-section',
          pageBuilder: (_, state) {
            final extra = state.extra is Map
                ? Map<String, dynamic>.from(state.extra as Map)
                : const <String, dynamic>{};
            return pageBuilder(
              state,
              AccountSectionScreen(
                title: (extra['title'] ?? 'Details').toString(),
                subtitle: extra['subtitle']?.toString(),
                description: extra['description']?.toString(),
                items: List<String>.from(extra['items'] ?? const <String>[]),
              ),
            );
          },
        ),
        GoRoute(
            path: '/tracking',
            pageBuilder: (_, state) =>
                pageBuilder(state, const BusTrackingScreen())),
        GoRoute(
          path: '/ticket/:bookingId',
          pageBuilder: (_, state) => pageBuilder(state,
              TicketScreen(bookingId: state.pathParameters['bookingId'] ?? '')),
        ),
      ],
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(api)),
        ChangeNotifierProvider(create: (_) => BusSearchProvider(api)),
        ChangeNotifierProvider(create: (_) => SeatSelectionProvider(api)),
        ChangeNotifierProvider(create: (_) => BookingProvider(api)),
        ChangeNotifierProvider(create: (_) => WalletProvider(api)),
        ChangeNotifierProvider(create: (_) => TrackingProvider(api)),
      ],
      child: MaterialApp.router(
        title: 'manabus',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        routerConfig: router,
        builder: (context, child) {
          final mediaQuery = MediaQuery.of(context);
          final width = mediaQuery.size.width;
          final minScale = width < 360 ? 0.88 : 0.92;
          final maxScale = width < 360 ? 0.95 : width < 430 ? 0.99 : 1.02;
          return MediaQuery(
            data: mediaQuery.copyWith(
              textScaler: mediaQuery.textScaler.clamp(
                minScaleFactor: minScale,
                maxScaleFactor: maxScale,
              ),
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
    );
  }
}
