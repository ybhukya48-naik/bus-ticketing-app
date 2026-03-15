import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/app_session.dart';
import '../../core/widgets/auth_gate.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  bool _requestedAfterLogin = false;
  String? _lastSeenToken;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<WalletProvider>().load());
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AuthProvider>();
    final token = AppSession.userToken;

    if (token != _lastSeenToken) {
      _lastSeenToken = token;
      _requestedAfterLogin = false;
      if (token == null) {
        context.read<WalletProvider>().clear();
      }
    }

    if (token == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('TripCash Wallet')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Login required to access wallet'),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => ensureLoggedIn(context, actionLabel: 'wallet access'),
                  child: const Text('Login / Sign Up'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final provider = context.watch<WalletProvider>();
    if (!_requestedAfterLogin && token != null && !provider.loading && provider.wallet == null) {
      _requestedAfterLogin = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => context.read<WalletProvider>().load());
    }
    final wallet = provider.wallet;
    final balance = wallet?['balance']?.toString() ?? '0';
    final promo = wallet?['promotional_balance']?.toString() ?? '0';
    final redeem = wallet?['redeemable_balance']?.toString() ?? '0';

    return Scaffold(
      appBar: AppBar(title: const Text('TripCash Wallet')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (provider.loading) const LinearProgressIndicator(),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Wallet Balance', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text('INR $balance', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text('Promotional: INR $promo\nRedeemable: INR $redeem'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton(onPressed: null, child: Text('Transaction History')),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: null, child: Text('Transfer Credits')),
        ],
      ),
    );
  }
}
