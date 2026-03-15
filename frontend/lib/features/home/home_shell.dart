import 'package:flutter/material.dart';
import 'dart:async';

import 'package:provider/provider.dart';

import '../../core/services/app_session.dart';
import '../../core/widgets/auth_gate.dart';
import '../../providers/auth_provider.dart';
import '../account/account_screen.dart';
import '../bookings/bookings_screen.dart';
import '../help/help_screen.dart';
import '../wallet/wallet_screen.dart';
import 'home_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;
  Timer? _nudgeTimer;

  final _pages = const [
    HomeScreen(),
    WalletScreen(),
    BookingsScreen(),
    HelpScreen(),
    AccountScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().hydrateSession();
    });
    _nudgeTimer = Timer(const Duration(seconds: 20), () {
      if (!mounted) {
        return;
      }
      showLoginNudge(context);
    });
  }

  @override
  void dispose() {
    _nudgeTimer?.cancel();
    super.dispose();
  }

  Future<void> _onNavTap(int index) async {
    if (index == 1) {
      final ok = await ensureLoggedIn(context, actionLabel: 'wallet access');
      if (!mounted) {
        return;
      }
      if (!ok) {
        return;
      }
    }
    if (index == 2) {
      final ok = await ensureLoggedIn(context, actionLabel: 'booking history');
      if (!mounted) {
        return;
      }
      if (!ok) {
        return;
      }
    }
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AuthProvider>();

    if (AppSession.userToken == null && _currentIndex != 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || AppSession.userToken != null || _currentIndex == 0) {
          return;
        }
        setState(() => _currentIndex = 0);
      });
    }

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onNavTap,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet), label: 'TripCash'),
          NavigationDestination(icon: Icon(Icons.confirmation_num_outlined), selectedIcon: Icon(Icons.confirmation_num), label: 'Bookings'),
          NavigationDestination(icon: Icon(Icons.support_agent_outlined), selectedIcon: Icon(Icons.support_agent), label: 'Help'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Account'),
        ],
      ),
    );
  }
}
