import 'package:flutter/material.dart';
import 'package:bus_ticketing_app/l10n/app_localizations.dart';
import 'package:bus_ticketing_app/services/wallet_service.dart';
import 'package:bus_ticketing_app/services/auth_service.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final WalletService _walletService = WalletService();
  final AuthService _authService = AuthService();
  
  Map<String, dynamic>? _walletData;
  bool _isLoading = true;
  String _activeFilter = 'All';

  @override
  void initState() {
    super.initState();
    _loadWalletData();
  }

  Future<void> _loadWalletData() async {
    setState(() => _isLoading = true);
    final token = await _authService.getToken();
    if (token != null) {
      final data = await _walletService.getWalletDetails(token);
      setState(() {
        _walletData = data;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.aiWallet, style: const TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadWalletData,
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadWalletData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBalanceCard(colorScheme),
              const SizedBox(height: 32),
              _buildQuickActions(colorScheme),
              const SizedBox(height: 32),
              _buildSavingsGoal(colorScheme),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.recentTransactions,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  _buildFilterDropdown(colorScheme),
                ],
              ),
              const SizedBox(height: 16),
              _buildTransactionList(colorScheme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSavingsGoal(ColorScheme colorScheme) {
    const double goalAmount = 2000.0;
    final double currentBalance = _walletData?['balance'] ?? 0.0;
    final double progress = (currentBalance / goalAmount).clamp(0.0, 1.0);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.travelSavingsGoal,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.nextTrip('Mumbai'),
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
              Icon(Icons.auto_graph_rounded, color: colorScheme.primary),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: colorScheme.primary.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₹${currentBalance.toStringAsFixed(0)} ${l10n.saved}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              Text(
                '${l10n.goal}: ₹${goalAmount.toStringAsFixed(0)}',
                style: TextStyle(
                  color: colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(ColorScheme colorScheme) {
    final l10n = AppLocalizations.of(context)!;
    final Map<String, String> filterLabels = {
      'All': l10n.all,
      'Debit': l10n.debit,
      'Credit': l10n.credit,
      'Reward': l10n.reward,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _activeFilter,
          icon: const Icon(Icons.filter_list_rounded, size: 18),
          style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 12),
          onChanged: (String? newValue) {
            if (newValue != null) setState(() => _activeFilter = newValue);
          },
          items: filterLabels.keys.map<DropdownMenuItem<String>>((String key) {
            return DropdownMenuItem<String>(
              value: key,
              child: Text(filterLabels[key]!),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildBalanceCard(ColorScheme colorScheme) {
    final balance = _walletData?['balance'] ?? 0.0;
    final savings = _walletData?['savings'] ?? 0.0;
    final cashback = _walletData?['cashback'] ?? 0.0;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colorScheme.primary, colorScheme.primary.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.currentBalance,
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '₹${balance.toStringAsFixed(2)}',
            style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _buildBalanceStat(l10n.savings, '₹${savings.toStringAsFixed(0)}', Icons.trending_up_rounded),
              const SizedBox(width: 24),
              _buildBalanceStat(l10n.cashback, '₹${cashback.toStringAsFixed(0)}', Icons.redeem_rounded),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceStat(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 16),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions(ColorScheme colorScheme) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildActionItem(Icons.add_rounded, l10n.addMoney, colorScheme),
        _buildActionItem(Icons.history_rounded, l10n.history, colorScheme),
        _buildActionItem(Icons.qr_code_scanner_rounded, l10n.scanAndPay, colorScheme),
        _buildActionItem(Icons.card_giftcard_rounded, l10n.rewards, colorScheme),
      ],
    );
  }

  Widget _buildActionItem(IconData icon, String label, ColorScheme colorScheme) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: colorScheme.primary),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildTransactionList(ColorScheme colorScheme) {
    var transactions = (_walletData?['transactions'] as List?) ?? [];
    final l10n = AppLocalizations.of(context)!;

    if (_activeFilter != 'All') {
      transactions = transactions.where((tx) {
        return tx['type'].toString().toLowerCase() == _activeFilter.toLowerCase();
      }).toList();
    }

    if (transactions.isEmpty) {
      String message = l10n.noTransactionsYet;
      if (_activeFilter != 'All') {
        final Map<String, String> filterLabels = {
          'Debit': l10n.debit,
          'Credit': l10n.credit,
          'Reward': l10n.reward,
        };
        message = l10n.noFilterTransactions(filterLabels[_activeFilter] ?? _activeFilter);
      }

      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              Icon(Icons.receipt_long_rounded, size: 48, color: Colors.grey[300]),
              const SizedBox(height: 16),
              Text(
                message,
                style: TextStyle(color: Colors.grey[500]),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final tx = transactions[index];
        final amount = (tx['amount'] as num).toDouble();
        final isDebit = tx['type'] == 'debit';
        final isReward = tx['type'] == 'reward';

        IconData icon = Icons.payment_rounded;
        if (tx['title'].toString().contains('Bus')) icon = Icons.directions_bus_rounded;
        if (tx['title'].toString().contains('Added')) icon = Icons.add_circle_rounded;
        if (isReward) icon = Icons.auto_awesome_rounded;

        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (isDebit ? Colors.red : (isReward ? Colors.orange : Colors.green)).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isDebit ? Colors.red : (isReward ? Colors.orange : Colors.green),
              size: 20,
            ),
          ),
          title: Text(
            tx['title'] as String,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          subtitle: Text(
            tx['date'] as String,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
          trailing: Text(
            '${isDebit ? "-" : "+"}₹${amount.abs().toStringAsFixed(0)}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isDebit ? Colors.black87 : Colors.green,
            ),
          ),
        );
      },
    );
  }
}
