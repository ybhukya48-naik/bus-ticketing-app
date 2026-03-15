import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/app_session.dart';
import '../../providers/auth_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late String source;
  late String destination;
  late String date;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    source = AppSession.source;
    destination = AppSession.destination;
    date = AppSession.journeyDate;
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AuthProvider>();
    final wallet = AppSession.userWalletBalance?.toStringAsFixed(0) ?? '0';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Book your next trip', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          _WalletBalanceCard(balance: wallet),
          const SizedBox(height: 12),
          const _TopModeTabs(),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Stack(
                    children: [
                      Column(
                        children: [
                          _FieldTile(
                            label: 'From',
                            value: source,
                            trailing: IconButton(
                              onPressed: _locating ? null : _locateMe,
                              icon: Icon(_locating ? Icons.my_location_outlined : Icons.gps_fixed),
                              tooltip: 'Locate Me',
                            ),
                            onTap: () async {
                              await context.push('/city-search?field=source');
                              if (!mounted) {
                                return;
                              }
                              setState(() => source = AppSession.source);
                            },
                          ),
                          const SizedBox(height: 10),
                          _FieldTile(
                            label: 'To',
                            value: destination,
                            onTap: () async {
                              await context.push('/city-search?field=destination');
                              if (!mounted) {
                                return;
                              }
                              setState(() => destination = AppSession.destination);
                            },
                          ),
                        ],
                      ),
                      Positioned(
                        right: 6,
                        top: 42,
                        child: Material(
                          color: Colors.white,
                          shape: const CircleBorder(),
                          elevation: 2,
                          child: IconButton(
                            icon: const Icon(Icons.swap_vert),
                            onPressed: () {
                              setState(() {
                                final oldSource = source;
                                source = destination;
                                destination = oldSource;
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _FieldTile(
                    label: 'Journey Date',
                    value: date,
                    icon: Icons.calendar_month_outlined,
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 90)),
                      );
                      if (picked != null) {
                        final mm = picked.month.toString().padLeft(2, '0');
                        final dd = picked.day.toString().padLeft(2, '0');
                        setState(() => date = '${picked.year}-$mm-$dd');
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: () {
                          final now = DateTime.now();
                          final mm = now.month.toString().padLeft(2, '0');
                          final dd = now.day.toString().padLeft(2, '0');
                          setState(() => date = '${now.year}-$mm-$dd');
                        },
                        child: const Text('Today'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () {
                          final tomorrow = DateTime.now().add(const Duration(days: 1));
                          final mm = tomorrow.month.toString().padLeft(2, '0');
                          final dd = tomorrow.day.toString().padLeft(2, '0');
                          setState(() => date = '${tomorrow.year}-$mm-$dd');
                        },
                        child: const Text('Tomorrow'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    value: true,
                    onChanged: (_) {},
                    title: const Text('Booking for women'),
                    subtitle: const Text('Show safer boarding and travel options'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        AppSession.source = source;
                        AppSession.destination = destination;
                        AppSession.journeyDate = date;
                        AppSession.addRecentRoute(source, destination);
                        context.push('/search-results');
                      },
                      child: const Text('Search Buses'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (AppSession.recentRoutes.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AppSession.recentRoutes.map((route) {
                        final from = route['source'] ?? '';
                        final to = route['destination'] ?? '';
                        return ActionChip(
                          label: Text('$from -> $to'),
                          onPressed: () {
                            setState(() {
                              source = from;
                              destination = to;
                            });
                          },
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.08, end: 0),
          const SizedBox(height: 14),
          const _QuickActions(),
          const SizedBox(height: 14),
          const _Section(title: 'Offers', child: _OfferBanners()),
          const SizedBox(height: 14),
          const _Section(title: 'Government RTCs', child: _RtcCards()),
          const SizedBox(height: 14),
          const _Section(title: 'Why choose us', child: _TrustBadges()),
        ],
      ),
    );
  }

  Future<void> _locateMe() async {
    setState(() => _locating = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        _showLocateMessage('Location services are disabled');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        _showLocateMessage('Location permission denied');
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      final nearest = _nearestPopularCity(position.latitude, position.longitude);
      setState(() => source = nearest);
      _showLocateMessage('Leaving from $nearest');
    } catch (_) {
      _showLocateMessage('Could not detect location, please select manually');
    } finally {
      if (mounted) {
        setState(() => _locating = false);
      }
    }
  }

  String _nearestPopularCity(double lat, double lng) {
    const cityPoints = {
      'Warangal': [17.9689, 79.5941],
      'Hanamkonda': [18.0050, 79.5620],
      'Kazipet': [17.9784, 79.5102],
      'Hyderabad': [17.3850, 78.4867],
      'Vijayawada': [16.5062, 80.6480],
      'Karimnagar': [18.4386, 79.1288],
      'Bengaluru': [12.9716, 77.5946],
    };

    String bestCity = 'Warangal';
    double bestDistance = double.infinity;

    cityPoints.forEach((city, point) {
      final distance = Geolocator.distanceBetween(lat, lng, point[0], point[1]);
      if (distance < bestDistance) {
        bestDistance = distance;
        bestCity = city;
      }
    });

    return bestCity;
  }

  void _showLocateMessage(String text) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

class _WalletBalanceCard extends StatelessWidget {
  final String balance;

  const _WalletBalanceCard({required this.balance});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(colors: [Color(0xFF004D40), Color(0xFF00796B)]),
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('AppCash', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
              SizedBox(height: 2),
              Text('Use wallet balance for instant checkout', style: TextStyle(color: Colors.white, fontSize: 12)),
            ],
          ),
          Text('INR $balance', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _TopModeTabs extends StatelessWidget {
  const _TopModeTabs();

  @override
  Widget build(BuildContext context) {
    const tabs = ['Buses', 'Flights', 'Trains', 'Hotels'];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (_, index) => Chip(
          label: Text(tabs[index]),
          backgroundColor: index == 0 ? AppColors.primaryRed.withOpacity(0.12) : AppColors.cardBackground,
          side: BorderSide.none,
        ),
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemCount: tabs.length,
      ),
    );
  }
}

class _FieldTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _FieldTile({required this.label, required this.value, this.icon = Icons.location_on_outlined, this.onTap, this.trailing});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryRed),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.textSecondary)),
                  Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Trip Assured', Icons.verified_user_outlined),
      ('Refer & Earn', Icons.card_giftcard_outlined),
      ('Credit Card', Icons.credit_card_outlined),
      ('Plan Trip', Icons.travel_explore_outlined),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Make it Local', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        GridView.builder(
          itemCount: items.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, childAspectRatio: 0.9),
          itemBuilder: (_, index) => Column(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primaryRed.withOpacity(0.1),
                child: Icon(items[index].$2, color: AppColors.primaryRed),
              ),
              const SizedBox(height: 6),
              Text(items[index].$1, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        )
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class _OfferBanners extends StatelessWidget {
  const _OfferBanners();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 130,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (_, i) => Container(
          width: 260,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(colors: [Color(0xFFEF5350), Color(0xFFE53935)]),
          ),
          padding: const EdgeInsets.all(14),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Flat 20% OFF', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
              SizedBox(height: 4),
              Text('On first intercity booking', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemCount: 2,
      ),
    );
  }
}

class _RtcCards extends StatelessWidget {
  const _RtcCards();

  @override
  Widget build(BuildContext context) {
    const rtcs = ['TSRTC', 'APSRTC', 'KSRTC'];
    return Row(
      children: rtcs
          .map(
            (rtc) => Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(rtc, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _TrustBadges extends StatelessWidget {
  const _TrustBadges();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: const [
        _Badge(title: '100M+', subtitle: 'Travellers'),
        _Badge(title: '24/7', subtitle: 'Support'),
        _Badge(title: '4.5+', subtitle: 'Ratings'),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final String title;
  final String subtitle;

  const _Badge({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: AppColors.primaryRed)),
        Text(subtitle),
      ],
    );
  }
}
