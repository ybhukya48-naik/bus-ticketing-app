import 'package:flutter/material.dart';
import 'package:bus_ticketing_app/services/auth_service.dart';
import 'package:bus_ticketing_app/booking_history_screen.dart';
import 'package:bus_ticketing_app/services/biometric_service.dart';
import 'package:bus_ticketing_app/l10n/app_localizations.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _username;
  bool _isLoading = true;
  bool _biometricEnabled = false;
  final BiometricService _biometricService = BiometricService();

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadBiometricStatus();
  }

  Future<void> _loadBiometricStatus() async {
    final enabled = await _biometricService.isBiometricEnabled();
    setState(() => _biometricEnabled = enabled);
  }

  Future<void> _loadUserData() async {
    final username = await AuthService().getUsername();
    if (mounted) {
      setState(() {
        _username = username;
        _isLoading = false;
      });
    }
  }

  void _logout() async {
    await AuthService().logout();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text(l10n.myProfile, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Profile Header
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.primary.withValues(alpha: 0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: colorScheme.primary.withValues(alpha: 0.1),
                          child: Icon(Icons.person_rounded, size: 50, color: colorScheme.primary),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _username ?? l10n.all,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          l10n.premiumMember,
                          style: TextStyle(color: Colors.grey[600], fontSize: 14),
                        ),
                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatItem(l10n.ticketsLabel, '24', Icons.confirmation_number_rounded, colorScheme),
                            _buildStatItem(l10n.pointsLabel, '1,250', Icons.stars_rounded, Colors.orange),
                            _buildStatItem(l10n.refundsLabel, '₹450', Icons.account_balance_wallet_rounded, Colors.green),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Referral Program Card
                  _buildReferralCard(colorScheme, l10n),
                  const SizedBox(height: 32),
                  
                  // Action List
                  _buildProfileItem(
                    icon: Icons.history_rounded,
                    title: l10n.myBookings,
                    subtitle: l10n.availableOffline,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const BookingHistoryScreen()),
                      );
                    },
                  ),
                  _buildProfileItem(
                    icon: Icons.payment_rounded,
                    title: l10n.savedPayments,
                    subtitle: l10n.savedPaymentsDesc,
                    onTap: () {},
                  ),
                  _buildProfileItem(
                    icon: Icons.notifications_none_rounded,
                    title: l10n.notificationsTitle,
                    subtitle: l10n.notificationsDesc,
                    onTap: () {},
                  ),
                  _buildBiometricToggle(l10n),
                  _buildProfileItem(
                    icon: Icons.help_outline_rounded,
                    title: l10n.helpSupport,
                    subtitle: l10n.helpSupportDesc,
                    onTap: () {},
                  ),
                  const SizedBox(height: 32),
                  
                  // Logout Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _logout,
                      icon: const Icon(Icons.logout_rounded),
                      label: Text(l10n.logoutLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
                        foregroundColor: Colors.redAccent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildReferralCard(ColorScheme colorScheme, AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
        children: [
          Row(
            children: [
              const Icon(Icons.card_giftcard_rounded, color: Colors.white, size: 32),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.referEarn('50'),
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      l10n.referDesc,
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white30),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'BUSGO50',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2),
                ),
                GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.referralCodeCopied)),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      l10n.copyLabel,
                      style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBiometricToggle(AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF6200EE).withValues(alpha: 0.05),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.fingerprint_rounded, color: Color(0xFF6200EE), size: 20),
        ),
        title: Text(l10n.biometricLogin, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(l10n.biometricDesc, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
        trailing: Switch.adaptive(
          value: _biometricEnabled,
          activeThumbColor: const Color(0xFF6200EE),
          activeTrackColor: const Color(0xFF6200EE).withValues(alpha: 0.5),
          onChanged: (value) async {
            if (value) {
              final canCheck = await _biometricService.isBiometricAvailable();
              if (canCheck) {
                final authenticated = await _biometricService.authenticate();
                if (authenticated) {
                  await _biometricService.setBiometricEnabled(true);
                  setState(() => _biometricEnabled = true);
                }
              } else {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.biometricsNotAvailable)),
                  );
                }
              }
            } else {
              await _biometricService.setBiometricEnabled(false);
              setState(() => _biometricEnabled = false);
            }
          },
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      ),
    );
  }

  Widget _buildProfileItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF6200EE).withValues(alpha: 0.05),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFF6200EE), size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, dynamic color) {
    Color iconColor = color is ColorScheme ? color.primary : color as Color;
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 10)),
      ],
    );
  }
}
