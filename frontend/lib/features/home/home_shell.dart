import 'package:flutter/material.dart';
import 'dart:async';

import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/app_session.dart';
import '../../core/widgets/auth_gate.dart';
import '../../providers/auth_provider.dart';
import '../account/account_screen.dart';
import '../bookings/bookings_screen.dart';
import '../parcel/parcel_screen.dart';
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

  void _handleTabRequest() {
    final requested = AppSession.homeTabRequest.value;
    if (requested == null || requested < 0 || requested > 4) {
      return;
    }
    if (_currentIndex != requested) {
      setState(() => _currentIndex = requested);
    }
    AppSession.homeTabRequest.value = null;
  }

  final _pages = const [
    HomeScreen(),
    BookingsScreen(),
    ParcelScreen(),
    WalletScreen(),
    AccountScreen(),
  ];

  @override
  void initState() {
    super.initState();
    AppSession.homeTabRequest.addListener(_handleTabRequest);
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
    AppSession.homeTabRequest.removeListener(_handleTabRequest);
    _nudgeTimer?.cancel();
    super.dispose();
  }

  Future<void> _onNavTap(int index) async {
    if (index == 1) {
      final ok = await ensureLoggedIn(context, actionLabel: 'booking history');
      if (!mounted) {
        return;
      }
      if (!ok) {
        return;
      }
    }
    if (index == 3) {
      final ok = await ensureLoggedIn(context, actionLabel: 'wallet access');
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
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xF2FFFFFF), Color(0xFFFFFFFF)],
          ),
          border: Border(
            top: BorderSide(color: AppColors.border, width: 0.5),
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x120F172A),
              blurRadius: 20,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onNavTap,
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home'),
            NavigationDestination(
                icon: Icon(Icons.confirmation_num_outlined),
                selectedIcon: Icon(Icons.confirmation_num),
                label: 'Bookings'),
            NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2),
                label: 'Parcel'),
            NavigationDestination(
                icon: Icon(Icons.account_balance_wallet_outlined),
                selectedIcon: Icon(Icons.account_balance_wallet),
                label: 'Wallet'),
            NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
