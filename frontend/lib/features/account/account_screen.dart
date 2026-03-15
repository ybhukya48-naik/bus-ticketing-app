import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/booking_api_service.dart';
import '../../core/services/app_session.dart';
import '../../core/widgets/auth_gate.dart';
import '../../providers/auth_provider.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _feedbackController = TextEditingController();
  final _bookingApi = BookingApiService();

  String? _lastToken;
  bool _loadingMeta = false;
  int _totalBookings = 0;
  int _upcomingTrips = 0;
  int _cancelledTrips = 0;
  final int _notificationCount = 3;

  @override
  void initState() {
    super.initState();
    _refreshMeta();
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AuthProvider>();

    final token = AppSession.userToken;
    if (token != _lastToken) {
      _lastToken = token;
      WidgetsBinding.instance.addPostFrameCallback((_) => _refreshMeta());
    }

    final name = AppSession.userName ?? 'Guest Traveler';
    final phone = AppSession.userPhone ?? (AppSession.userToken == null ? 'Login to sync profile' : 'Phone not added');
    final email = AppSession.userEmail;
    final city = AppSession.userCity ?? AppSession.source;
    final wallet = AppSession.userWalletBalance?.toStringAsFixed(0) ?? '0';

    final primaryOptions = [
      _AccountOption('Current city', city, Icons.location_city_outlined),
      _AccountOption('Cancel booking', '$_upcomingTrips active trips • $_cancelledTrips cancelled', Icons.event_busy_outlined),
      _AccountOption('Refer friend', 'Share code and earn AppCash', Icons.card_giftcard_outlined),
      _AccountOption('Notifications', '$_notificationCount updates', Icons.notifications_outlined),
    ];

    final extra = [
      _AccountOption('News & Blog', 'Travel trends, route alerts, and updates', Icons.newspaper_outlined),
      _AccountOption('Contests', 'Monthly offers and AppCash rewards', Icons.emoji_events_outlined),
      _AccountOption('Feedback', 'Tell us your app and journey experience', Icons.rate_review_outlined),
      _AccountOption('FAQs', 'Booking, cancellation, wallet, and refunds', Icons.quiz_outlined),
      _AccountOption('Terms', 'Fare rules, cancellation windows, liabilities', Icons.description_outlined),
      _AccountOption('Privacy', 'How your profile and booking data is used', Icons.privacy_tip_outlined),
      _AccountOption('About', 'BussApp travel and operator network details', Icons.info_outline),
      _AccountOption('Contact', 'Support channels for urgent help', Icons.support_agent_outlined),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFFE9F5EE),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.account_balance_wallet_outlined),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      AppSession.userToken == null
                          ? 'Login to unlock AppCash and trip-based rewards'
                          : 'AppCash: INR $wallet • Bookings: $_totalBookings',
                    ),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(name),
              subtitle: Text([phone, if (email != null && email.isNotEmpty) email, if (city.isNotEmpty) city].join('\n')),
              isThreeLine: true,
              onTap: () {
                if (AppSession.userToken == null) {
                  context.push('/login');
                }
              },
            ),
          ),
          if (_loadingMeta) const Padding(padding: EdgeInsets.symmetric(vertical: 6), child: LinearProgressIndicator()),
          const SizedBox(height: 10),
          ...primaryOptions.map(
            (item) => Card(
              child: ListTile(
                leading: Icon(item.icon),
                title: Text(item.title),
                subtitle: Text(item.subtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _handlePrimaryAction(item.title),
              ),
            ),
          ),
          if (AppSession.savedPassengers.isNotEmpty) ...[
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Saved Passengers', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    ...AppSession.savedPassengers.map((saved) {
                      final pName = saved['name']?.toString() ?? saved['fullName']?.toString() ?? 'Passenger';
                      final pAge = saved['age']?.toString() ?? '-';
                      final pGender = saved['gender']?.toString() ?? '-';
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(pName),
                        subtitle: Text('Age: $pAge • Gender: $pGender'),
                        leading: const Icon(Icons.badge_outlined),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          ...extra.map(
            (item) => Card(
              child: ListTile(
                leading: Icon(item.icon),
                title: Text(item.title),
                subtitle: Text(item.subtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _handleSecondaryAction(item.title),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (AppSession.userToken == null)
            ElevatedButton(
              onPressed: () => context.push('/login'),
              child: const Text('Login / Sign Up'),
            )
          else
            ElevatedButton(
              onPressed: () async {
                await context.read<AuthProvider>().logout();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logged out. Redirected to Home.')));
                }
              },
              child: const Text('Logout'),
            ),
        ],
      ),
    );
  }

  Future<void> _refreshMeta() async {
    final token = AppSession.userToken;
    if (token == null) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loadingMeta = false;
        _totalBookings = 0;
        _upcomingTrips = 0;
        _cancelledTrips = 0;
      });
      return;
    }

    setState(() => _loadingMeta = true);
    try {
      final bookings = await _bookingApi.userBookings(token);
      final now = DateTime.now();
      var upcoming = 0;
      var cancelled = 0;

      for (final raw in bookings) {
        final booking = Map<String, dynamic>.from(raw as Map);
        final status = (booking['status']?.toString() ?? '').toLowerCase();
        final departure = DateTime.tryParse(booking['departure_time']?.toString() ?? '');
        if (status == 'cancelled') {
          cancelled++;
          continue;
        }
        if (status == 'confirmed' || status == 'payment_pending') {
          if (departure == null || departure.isAfter(now)) {
            upcoming++;
          }
        }
      }

      if (!mounted) {
        return;
      }
      setState(() {
        _totalBookings = bookings.length;
        _upcomingTrips = upcoming;
        _cancelledTrips = cancelled;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _totalBookings = 0;
        _upcomingTrips = 0;
        _cancelledTrips = 0;
      });
    } finally {
      if (mounted) {
        setState(() => _loadingMeta = false);
      }
    }
  }

  Future<void> _handlePrimaryAction(String action) async {
    if (action == 'Current city') {
      await context.push('/city-search?field=source');
      if (!mounted) {
        return;
      }
      setState(() {
        AppSession.userCity = AppSession.source;
      });
      return;
    }

    if (action == 'Cancel booking') {
      final ok = await ensureLoggedIn(context, actionLabel: 'booking management');
      if (!ok || !mounted) {
        return;
      }
      context.push('/bookings');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Open the Cancelled tab to review cancelled tickets.')),
      );
      return;
    }

    if (action == 'Refer friend') {
      final seed = (AppSession.username ?? AppSession.userName ?? 'TRIPUSER').toUpperCase().replaceAll(' ', '');
      final code = seed.length > 8 ? seed.substring(0, 8) : seed;
      await context.push(
        '/account-section',
        extra: {
          'title': 'Refer friend',
          'subtitle': 'Share with your contacts',
          'description': 'Invite friends and both of you get AppCash on first confirmed booking.',
          'items': ['Referral code: $code', 'Share to WhatsApp', 'Share to SMS', 'Share copy link'],
        },
      );
      return;
    }

    if (action == 'Notifications') {
      await context.push(
        '/account-section',
        extra: {
          'title': 'Notifications',
          'subtitle': 'Latest updates',
          'description': 'Trip reminders, fare alerts, and wallet updates.',
          'items': [
            'Fare drop alert: Warangal -> Hyderabad now starts at INR 449',
            'Trip reminder: Boarding starts 30 mins before departure',
            'Cashback credited: INR 20 AppCash added after your last booking',
          ],
        },
      );
    }
  }

  Future<void> _handleSecondaryAction(String action) async {
    if (action == 'Feedback') {
      _feedbackController.clear();
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Share Feedback'),
          content: TextField(
            controller: _feedbackController,
            maxLines: 4,
            decoration: const InputDecoration(hintText: 'Tell us what we can improve'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final text = _feedbackController.text.trim();
                Navigator.of(ctx).pop();
                AppSession.addRecentIssue('Feedback', text.isEmpty ? 'General feedback submitted' : text);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Thanks. Your feedback has been recorded.')),
                );
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      );
      return;
    }

    final content = {
      'News & Blog': 'Daily travel updates, route alerts, and seasonal deals from operators.',
      'Contests': 'Join monthly booking contests and win bonus AppCash.',
      'FAQs': 'Find quick answers about booking, cancellation, refunds, and seat selection.',
      'Terms': 'Standard booking terms, cancellation windows, and customer obligations.',
      'Privacy': 'How profile, booking, and payment metadata is handled and protected.',
      'About': 'BussApp helps users compare operators and book intercity travel quickly.',
      'Contact': 'Support: support@bussapp.local | +91 90000 00000',
    }[action];

    if (content == null) {
      return;
    }

    await context.push(
      '/account-section',
      extra: {
        'title': action,
        'subtitle': 'Details',
        'description': content,
      },
    );
  }
}

class _AccountOption {
  final String title;
  final String subtitle;
  final IconData icon;

  const _AccountOption(this.title, this.subtitle, this.icon);
}
