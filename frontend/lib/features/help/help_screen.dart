import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/app_session.dart';
import '../../core/services/booking_api_service.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final _service = BookingApiService();
  List<dynamic> _recentTrips = const [];

  @override
  void initState() {
    super.initState();
    _loadRecentTrips();
  }

  @override
  Widget build(BuildContext context) {
    final issues = AppSession.recentIssues;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Help'),
        actions: [
          IconButton(
              onPressed: _loadRecentTrips, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        children: [
          Row(
            children: [
              Text('Need help with this trip?',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const Spacer(),
              TextButton(
                onPressed: _recentTrips.isEmpty
                    ? null
                    : () => context.push(
                          '/account-section',
                          extra: {
                            'title': 'Recent Trips',
                            'subtitle': 'Support context',
                            'description':
                                'These are your latest trips used for support requests.',
                            'items': _recentTrips
                                .map((trip) =>
                                    '${trip['source_city']} -> ${trip['destination_city']} (${trip['status']})')
                                .toList(),
                          },
                        ),
                child: const Text('View all'),
              ),
            ],
          ),
          if (_recentTrips.isEmpty)
            const _EmptySupportState(
              icon: Icons.luggage_outlined,
              title: 'No recent trips',
              subtitle: 'Your latest booked trips will appear here.',
            )
          else
            ..._recentTrips.take(3).map((raw) {
              final trip = Map<String, dynamic>.from(raw as Map);
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.directions_bus_outlined),
                  title: Text(
                      '${trip['source_city']} -> ${trip['destination_city']}'),
                  subtitle:
                      Text('${trip['departure_time']} • ${trip['status']}'),
                  trailing: const Icon(Icons.chevron_right),
                ),
              );
            }),
          const SizedBox(height: 10),
          Row(
            children: [
              Text('Recent issues',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const Spacer(),
              TextButton(
                onPressed: issues.isEmpty
                    ? null
                    : () => context.push(
                          '/account-section',
                          extra: {
                            'title': 'Recent Issues',
                            'subtitle': 'Support history',
                            'description':
                                'Track your previously reported issues here.',
                            'items': issues
                                .map((issue) =>
                                    '${issue['title']}: ${issue['detail']}')
                                .toList(),
                          },
                        ),
                child: const Text('View all'),
              ),
            ],
          ),
          if (issues.isEmpty)
            const _EmptySupportState(
              icon: Icons.folder_open_outlined,
              title: 'No recent issues',
              subtitle: 'Reported issues and feedback will appear here.',
            )
          else
            ...issues.take(5).map(
                  (issue) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.report_problem_outlined),
                      title: Text(issue['title'] ?? 'Issue'),
                      subtitle: Text(issue['detail'] ?? ''),
                      trailing: const Icon(Icons.chevron_right),
                    ),
                  ),
                ),
          const SizedBox(height: 12),
          Text('FAQ',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 7),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.6,
            children: [
              _FaqCard(
                  title: 'Bus FAQ',
                  icon: Icons.directions_bus,
                  onTap: () => _openTopic('Bus FAQ')),
              _FaqCard(
                  title: 'Train FAQ',
                  icon: Icons.train_outlined,
                  onTap: () => _openTopic('Train FAQ')),
              _FaqCard(
                  title: 'Hotels FAQ',
                  icon: Icons.hotel_outlined,
                  onTap: () => _openTopic('Hotels FAQ')),
              _FaqCard(
                  title: 'Metro FAQ',
                  icon: Icons.tram_outlined,
                  onTap: () => _openTopic('Metro FAQ')),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 74,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: const [
                _GuideCard(title: 'How ticket works'),
                SizedBox(width: 8),
                _GuideCard(title: 'Payment failure help'),
                SizedBox(width: 8),
                _GuideCard(title: 'Cancellation policy'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _loadRecentTrips() async {
    final token = AppSession.userToken;
    if (token == null) {
      if (!mounted) {
        return;
      }
      setState(() => _recentTrips = const []);
      return;
    }

    try {
      final bookings = await _service.userBookings(token);
      if (!mounted) {
        return;
      }
      setState(() {
        _recentTrips = bookings;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _recentTrips = const []);
    }
  }

  void _openTopic(String title) {
    context.push(
      '/account-section',
      extra: {
        'title': title,
        'subtitle': 'Knowledge base',
        'description':
            'This section contains common support guidance for $title.',
      },
    );
  }
}

class _EmptySupportState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptySupportState(
      {required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6, bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: const Color(0xFFF7F7FB),
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: const Color(0xFF6D7890)),
          const SizedBox(height: 8),
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          const SizedBox(height: 4),
          Text(subtitle, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _FaqCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _FaqCard(
      {required this.title, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon),
              const SizedBox(height: 6),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  final String title;

  const _GuideCard({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      decoration: BoxDecoration(
        color: const Color(0xFFFDEBEC),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(12),
      child: Center(
        child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}
