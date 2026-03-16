import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/app_session.dart';
import '../../core/widgets/app_notification.dart';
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
    WidgetsBinding.instance
        .addPostFrameCallback((_) => context.read<WalletProvider>().load());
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
        appBar: AppBar(title: const Text('Travel Wallet')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppColors.accentGold.withAlpha(25), AppColors.accentGold.withAlpha(15)],
                    ),
                  ),
                  child: const Icon(Icons.account_balance_wallet_outlined,
                      size: 36, color: AppColors.accentGold),
                ),
                const SizedBox(height: 14),
                const Text('Sign in to access wallet',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('Add money, earn cashback, and pay faster',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 16),
                SizedBox(
                  width: 200,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ElevatedButton(
                      onPressed: () =>
                          ensureLoggedIn(context, actionLabel: 'wallet access'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                      ),
                      child: const Text('Login / Sign Up'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final provider = context.watch<WalletProvider>();
    if (!_requestedAfterLogin && !provider.loading && provider.wallet == null) {
      _requestedAfterLogin = true;
      WidgetsBinding.instance
          .addPostFrameCallback((_) => context.read<WalletProvider>().load());
    }

    final wallet = provider.wallet;
    final balance = double.tryParse(wallet?['balance']?.toString() ?? '0') ?? 0;
    final promo =
        double.tryParse(wallet?['promotional_balance']?.toString() ?? '0') ?? 0;
    final redeem =
        double.tryParse(wallet?['redeemable_balance']?.toString() ?? '0') ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Travel Wallet')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        children: [
          if (provider.loading) const LinearProgressIndicator(),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(30),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 10),
                    const Text('Available Balance',
                        style: TextStyle(
                            color: Colors.white70, fontWeight: FontWeight.w600, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 10),
                Text('INR ${balance.toStringAsFixed(0)}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                      'Fast booking payments | Instant refunds | Cashback rewards',
                      style: TextStyle(color: Color(0xDDFFFFFF), fontSize: 11)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                  child: _BalanceMiniCard(title: 'Cashback', amount: promo)),
              const SizedBox(width: 10),
              Expanded(
                  child: _BalanceMiniCard(title: 'Redeemable', amount: redeem)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Recharge options',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [100, 250, 500, 1000]
                .map(
                  (amount) => GestureDetector(
                    onTap: () => _addMoney(provider, amount.toDouble()),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('+ INR $amount',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13)),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          Text('Recent transactions',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          if (provider.history.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text('No wallet transactions yet.'),
              ),
            ),
          ...provider.history.map((raw) {
            final item = Map<String, dynamic>.from(raw as Map);
            final amountValue =
                double.tryParse(item['amount']?.toString() ?? '0') ?? 0;
            final type = (item['transaction_type'] ?? '').toString();
            final isCredit = type == 'credit' || type == 'refund';
            final sign = isCredit ? '+' : '-';
            return _TransactionTile(
              title: type.isEmpty ? 'Wallet Activity' : _titleCase(type),
              subtitle: item['description']?.toString() ?? 'Wallet transaction',
              amount: '$sign INR ${amountValue.toStringAsFixed(0)}',
              positive: isCredit,
            );
          }),
        ],
      ),
    );
  }

  Future<void> _addMoney(WalletProvider provider, double amount) async {
    try {
      await provider.addMoney(amount);
      if (!mounted) {
        return;
      }
      AppNotification.show(context,
          message: 'INR ${amount.toStringAsFixed(0)} added to wallet',
          type: NotificationType.success);
    } catch (error) {
      final requiresLogin = error.toString().toLowerCase().contains('session expired') ||
          error.toString().toLowerCase().contains('401');
      if (requiresLogin) {
        final ok = await ensureLoggedIn(context, actionLabel: 'wallet top-up');
        if (!mounted || !ok) {
          return;
        }
        try {
          await provider.addMoney(amount);
          if (!mounted) {
            return;
          }
          AppNotification.show(context,
              message: 'INR ${amount.toStringAsFixed(0)} added to wallet',
              type: NotificationType.success);
          return;
        } catch (retryError) {
          if (!mounted) {
            return;
          }
          AppNotification.show(context,
              message: 'Could not add money: $retryError',
              type: NotificationType.error);
          return;
        }
      }
      if (!mounted) {
        return;
      }
      AppNotification.show(context,
          message: 'Could not add money: $error',
          type: NotificationType.error);
    }
  }

  String _titleCase(String value) {
    if (value.isEmpty) {
      return value;
    }
    final cleaned = value.replaceAll('_', ' ');
    return cleaned[0].toUpperCase() + cleaned.substring(1);
  }
}

class _BalanceMiniCard extends StatelessWidget {
  final String title;
  final double amount;

  const _BalanceMiniCard({required this.title, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Text('INR ${amount.toStringAsFixed(0)}',
                style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppColors.accentGold)),
          ],
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String amount;
  final bool positive;

  const _TransactionTile({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.positive,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              positive ? const Color(0xFFE6F5EE) : const Color(0xFFFFF1E7),
          child: Icon(positive ? Icons.south_west : Icons.north_east,
              color: positive ? AppColors.success : AppColors.warning),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: Text(
          amount,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: positive ? AppColors.success : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
