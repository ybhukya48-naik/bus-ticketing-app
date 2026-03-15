import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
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
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.account_balance_wallet_outlined,
                    size: 44, color: AppColors.accentGold),
                const SizedBox(height: 10),
                const Text('Login required to access wallet'),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () =>
                      ensureLoggedIn(context, actionLabel: 'wallet access'),
                  child: const Text('Login / Sign Up'),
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
        padding: const EdgeInsets.all(16),
        children: [
          if (provider.loading) const LinearProgressIndicator(),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.circular(18)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Available Balance',
                    style: TextStyle(
                        color: Colors.white70, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text('INR ${balance.toStringAsFixed(0)}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                const Text(
                    'Fast booking payments | Instant refunds | Cashback rewards',
                    style: TextStyle(color: Color(0xF2FFFFFF))),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: _BalanceMiniCard(title: 'Cashback', amount: promo)),
              const SizedBox(width: 10),
              Expanded(
                  child: _BalanceMiniCard(title: 'Redeemable', amount: redeem)),
            ],
          ),
          const SizedBox(height: 12),
          Text('Recharge options',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [100, 250, 500, 1000]
                .map(
                  (amount) => ActionChip(
                    label: Text('Add INR $amount'),
                    onPressed: () => _addMoney(provider, amount.toDouble()),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          Text('Recent transactions',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('INR ${amount.toStringAsFixed(0)} added to wallet')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not add money: $error')),
      );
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
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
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
      margin: const EdgeInsets.only(bottom: 8),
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
            fontWeight: FontWeight.w800,
            color: positive ? AppColors.success : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
