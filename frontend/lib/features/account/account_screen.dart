import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/app_session.dart';
import '../../core/services/mobility_hub_api_service.dart';
import '../../core/widgets/app_notification.dart';
import '../../core/widgets/auth_gate.dart';
import '../../providers/auth_provider.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final MobilityHubApiService _hubService = MobilityHubApiService();
  Map<String, dynamic> _stats = const {
    'tripsCompleted': 0,
    'distanceTravelledKm': 0,
    'rewardsEarned': 0,
  };

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final token = AppSession.userToken;
    if (token == null) {
      return;
    }
    try {
      final stats = await _hubService.profileStats(token);
      if (!mounted) {
        return;
      }
      setState(() => _stats = stats);
    } catch (_) {
      // Keep fallback values if API is not available.
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AuthProvider>();

    final loggedIn = AppSession.userToken != null;
    final name = AppSession.userName ?? 'Guest Traveler';
    final email = AppSession.userEmail ?? 'Login to sync profile';
    final phone = AppSession.userPhone ?? 'Phone not added';
    final avatar = AppSession.userPhotoUrl;

    final menuItems = [
      _MenuItem('My Bookings', 'View tickets and history',
          Icons.confirmation_num_outlined, () => context.push('/bookings')),
      _MenuItem('Travel Wallet', 'Recharge, cashback, refunds',
          Icons.account_balance_wallet_outlined, () => context.push('/wallet')),
      _MenuItem('Parcel Bookings', 'Manage parcel shipments',
          Icons.inventory_2_outlined, () => context.push('/parcel')),
        _MenuItem('Live Tracking', 'Track active buses in real time',
          Icons.location_searching_outlined, () => context.push('/tracking')),
      _MenuItem(
          'Rewards & Offers',
          'Earn and redeem benefits',
          Icons.card_giftcard_outlined,
          () => _openInfo(context, 'Rewards & Offers')),
      _MenuItem('Saved Routes', 'Quick city combinations', Icons.route_outlined,
          () => _openInfo(context, 'Saved Routes')),
      _MenuItem('Help & Support', 'Contact Transitra support',
          Icons.support_agent_outlined, () => context.push('/help')),
      _MenuItem('Transport Intelligence', 'All 13 strategic product features',
          Icons.auto_graph_outlined,
          () => context.push('/transport-intelligence')),
        _MenuItem('Admin Dashboard', 'Operations and control room',
          Icons.admin_panel_settings_outlined, () => context.push('/admin-login')),
      _MenuItem('Settings', 'Preferences and security', Icons.settings_outlined,
          () => _openInfo(context, 'Settings')),
    ];

    final featureSpotlights = [
      _FeatureSpotlight(
        title: 'Journey Intelligence',
        subtitle: 'Live assurance score, crowd prediction, and boarding priority',
        icon: Icons.insights_outlined,
        accent: const Color(0xFF2563EB),
        actionLabel: 'How To Use',
        onTap: () => _openFeatureGuide(
          context,
          title: 'Journey Intelligence',
          steps: const [
            'Search buses and open Bus Details.',
            'Scroll to Journey Assurance.',
            'Review assurance score, crowd level, and recommendation.',
          ],
        ),
      ),
      _FeatureSpotlight(
        title: 'Smart Seat + Waitlist',
        subtitle: 'Auto seat suggestions and one-tap waitlist join when seats fill up',
        icon: Icons.event_seat_outlined,
        accent: const Color(0xFF0F766E),
        actionLabel: 'Open Seats',
        onTap: () => context.push('/seat-selection'),
      ),
      _FeatureSpotlight(
        title: 'Live Tracking + SOS',
        subtitle: 'Track buses in real time and trigger emergency alert quickly',
        icon: Icons.sos_outlined,
        accent: const Color(0xFFB45309),
        actionLabel: 'Track Now',
        onTap: () => context.push('/tracking'),
      ),
      _FeatureSpotlight(
        title: 'Top 13 Strong Points',
        subtitle: 'Full transport intelligence roadmap with concept + examples',
        icon: Icons.auto_graph_outlined,
        accent: const Color(0xFF1E40AF),
        actionLabel: 'Open Vision',
        onTap: () => context.push('/transport-intelligence'),
      ),
      _FeatureSpotlight(
        title: 'Admin Control Center',
        subtitle: 'Manage operations, incidents, and bookings through admin dashboard',
        icon: Icons.admin_panel_settings_outlined,
        accent: const Color(0xFF7C3AED),
        actionLabel: 'Admin Login',
        onTap: () => context.push('/admin-login'),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white24,
                  backgroundImage: avatar != null && avatar.isNotEmpty
                      ? NetworkImage(avatar)
                      : null,
                  child: avatar == null || avatar.isEmpty
                      ? const Icon(Icons.person_outline,
                          color: Colors.white, size: 26)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(email,
                          style: const TextStyle(color: Color(0xE6FFFFFF))),
                      Text(phone,
                          style: const TextStyle(color: Color(0xE6FFFFFF))),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 420.ms).slideY(begin: 0.08, end: 0),
          const SizedBox(height: 8),
          _StatGrid(stats: _stats)
              .animate()
              .fadeIn(delay: 80.ms, duration: 360.ms)
              .slideY(begin: 0.08, end: 0),
          const SizedBox(height: 8),
          _UpdatedFeaturesSection(features: featureSpotlights),
          const SizedBox(height: 8),
          ...menuItems.map(
            (item) => Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primaryNavy.withAlpha(15),
                  child: Icon(item.icon, color: AppColors.primaryNavy),
                ),
                title: Text(item.title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(item.subtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  if (!loggedIn &&
                      (item.title == 'My Bookings' ||
                          item.title == 'Travel Wallet' ||
                          item.title == 'Parcel Bookings')) {
                    final ok = await ensureLoggedIn(context,
                        actionLabel: item.title.toLowerCase());
                    if (!context.mounted || !ok) {
                      return;
                    }
                  }
                  item.onTap();
                },
              ),
            ),
          ),
          const SizedBox(height: 6),
          if (!loggedIn)
            SizedBox(
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ElevatedButton(
                  onPressed: () => context.push('/login'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  ),
                  child: const Text('Login / Sign Up'),
                ),
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () async {
                  await context.read<AuthProvider>().logout();
                  if (context.mounted) {
                    AppNotification.show(context, message: 'Logged out successfully.', type: NotificationType.success);
                  }
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(color: AppColors.error.withAlpha(80)),
                ),
                child: const Text('Logout'),
              ),
            ),
        ],
      ),
    );
  }

  void _openInfo(BuildContext context, String title) {
    final description = {
      'Rewards & Offers':
          'Collect rewards from every ride, festival campaigns, and wallet promotions.',
      'Saved Routes':
          'Pin your favorite routes for one-tap search and quick booking.',
      'Settings':
          'Manage notification preferences, language, and account privacy controls.',
    }[title];

    context.push(
      '/account-section',
      extra: {
        'title': title,
        'subtitle': 'Details',
        'description': description ?? '',
      },
    );
  }

  void _openFeatureGuide(
    BuildContext context, {
    required String title,
    required List<String> steps,
  }) {
    context.push(
      '/account-section',
      extra: {
        'title': title,
        'subtitle': 'Feature Guide',
        'description': 'Access path in app',
        'items': steps,
      },
    );
  }
}

class _StatGrid extends StatelessWidget {
  final Map<String, dynamic> stats;

  const _StatGrid({required this.stats});

  @override
  Widget build(BuildContext context) {
    final trips = (stats['tripsCompleted'] as num?)?.toInt() ?? 0;
    final distance = (stats['distanceTravelledKm'] as num?)?.toDouble() ?? 0;
    final rewards = (stats['rewardsEarned'] as num?)?.toDouble() ?? 0;

    final cards = [
      ('Trips Completed', '$trips', Icons.directions_bus_outlined),
      (
        'Distance Travelled',
        '${distance.toStringAsFixed(0)} km',
        Icons.timeline_outlined
      ),
      (
        'Rewards Earned',
        'INR ${rewards.toStringAsFixed(0)}',
        Icons.stars_outlined
      ),
    ];

    return Row(
      children: cards
          .map(
            (item) => Expanded(
              child: Card(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                  child: Column(
                    children: [
                      Icon(item.$3, color: AppColors.highlightTeal),
                      const SizedBox(height: 6),
                      Text(item.$2,
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(item.$1,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _MenuItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _MenuItem(this.title, this.subtitle, this.icon, this.onTap);
}

class _FeatureSpotlight {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final String actionLabel;
  final VoidCallback onTap;

  const _FeatureSpotlight({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.actionLabel,
    required this.onTap,
  });
}

class _UpdatedFeaturesSection extends StatelessWidget {
  final List<_FeatureSpotlight> features;

  const _UpdatedFeaturesSection({required this.features});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEAF2FF), Color(0xFFF8FBFF)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD7E5FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Updated Features',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Quick access to all newly added capabilities',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          ...features.asMap().entries.map((entry) {
            final index = entry.key;
            final feature = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x100F172A),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: feature.accent.withAlpha(30),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(feature.icon, color: feature.accent),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(feature.title,
                            style: const TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 3),
                        Text(
                          feature.subtitle,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 30,
                          child: ElevatedButton(
                            onPressed: feature.onTap,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: feature.accent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(feature.actionLabel),
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            )
                .animate()
                .fadeIn(delay: (index * 70 + 120).ms, duration: 300.ms)
                .slideX(begin: 0.04, end: 0);
          })
        ],
      ),
    );
  }
}
