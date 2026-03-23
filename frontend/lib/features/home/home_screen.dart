import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/app_session.dart';
import '../../core/services/mobility_hub_api_service.dart';
import '../../core/services/parcel_api_service.dart';
import '../../core/widgets/app_notification.dart';
import '../../core/widgets/auth_gate.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late String source;
  late String destination;
  late String date;
  int passengers = 1;
  bool bookingForWomen = true;
  bool _locating = false;
  final MobilityHubApiService _hubService = MobilityHubApiService();
  final ParcelApiService _parcelService = ParcelApiService();
  List<Map<String, dynamic>> _offers = const [];
  List<Map<String, dynamic>> _ads = const [];
  List<Map<String, dynamic>> _hotels = const [];

  @override
  void initState() {
    super.initState();
    source = AppSession.source;
    destination = AppSession.destination;
    date = AppSession.journeyDate;
    _loadHubData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AppSession.userToken != null) {
        context.read<WalletProvider>().load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AuthProvider>();
    final walletProvider = context.watch<WalletProvider>();
    final walletData = walletProvider.wallet;
    final wallet = walletData != null
        ? (double.tryParse(walletData['balance']?.toString() ?? '0') ?? 0).toStringAsFixed(0)
        : AppSession.userWalletBalance?.toStringAsFixed(0) ?? '0';

    return SafeArea(
      child: Stack(
        children: [
          const Positioned.fill(child: _LuxuryBackground()),
          ListView(
            padding: EdgeInsets.zero,
            children: [
          // Colorful gradient header
          Container(
            margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF071A52), Color(0xFF0B2C82), Color(0xFF0A4BAF)],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x2B0F172A),
                  blurRadius: 32,
                  offset: Offset(0, 14),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  top: -40,
                  right: -24,
                  child: Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withAlpha(24),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -44,
                  left: -26,
                  child: Container(
                    width: 170,
                    height: 170,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [Color(0x66FBBF24), Color(0x00FBBF24)],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(color: Colors.black.withAlpha(25), blurRadius: 8),
                        ],
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.goldGradient,
                        ),
                        child: const Icon(Icons.directions_bus_filled_rounded,
                            color: Colors.white, size: 20),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'manabus',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: Colors.white.withAlpha(32),
                        border: Border.all(color: Colors.white.withAlpha(62)),
                      ),
                      child: const Text(
                        'PREMIUM UI',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Smart Travel. Seamless Logistics.',
                  style: TextStyle(
                    color: Colors.white.withAlpha(200),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(35),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.white.withAlpha(60)),
                  ),
                  child: const Text(
                    'UPDATED BUILD - 23 MAR',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                // Wallet banner or Login/Signup buttons
                if (AppSession.userToken != null)
                  _GlassPanel(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.account_balance_wallet, color: AppColors.accentGold, size: 16),
                                const SizedBox(width: 6),
                                Text('Travel Wallet',
                                    style: TextStyle(
                                        color: Colors.white.withAlpha(200), fontWeight: FontWeight.w600, fontSize: 12)),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text('Fast checkout & cashback',
                                style: TextStyle(color: Colors.white.withAlpha(140), fontSize: 11)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: AppColors.goldGradient,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('INR $wallet',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: _GlassPanel(
                          padding: EdgeInsets.zero,
                          child: OutlinedButton.icon(
                            onPressed: () => context.push('/login'),
                            icon: const Icon(Icons.login, size: 18),
                            label: const Text('Login'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(color: Colors.white.withAlpha(80)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => context.push('/login?mode=signup'),
                          icon: const Icon(Icons.person_add, size: 18),
                          label: const Text('Sign Up'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accentGold,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _ModeTabs(),
                const SizedBox(height: 10),
                _travelSearchCard()
                    .animate()
                    .fadeIn(duration: 350.ms)
                    .slideY(begin: 0.06, end: 0),
                const SizedBox(height: 10),
                const _SectionTitle('Updated Features'),
                const SizedBox(height: 6),
                const _UpdatedFeaturesStrip(),
                const SizedBox(height: 10),
                const _SectionTitle('Service Categories'),
                const SizedBox(height: 6),
                _ServiceGrid(onSelect: _onServiceTap),
                const SizedBox(height: 10),
                const _SectionTitle('Offers & Promotions'),
                const SizedBox(height: 6),
                _OfferCarousel(offers: _offers, onOfferTap: _onOfferTap),
                const SizedBox(height: 10),
                const _SectionTitle('Parcel & Logistics'),
                const SizedBox(height: 6),
                _ParcelCard(
                    onBook: _openParcelBookingDialog,
                    onTrack: _openParcelTrackDialog),
                const SizedBox(height: 10),
                const _SectionTitle('Local Business Ads'),
                const SizedBox(height: 6),
                _BusinessAdsSection(ads: _ads, onExplore: _openAdDetails),
                const SizedBox(height: 10),
                const _SectionTitle('Hotel Deals'),
                const SizedBox(height: 6),
                _HotelDealsSection(hotels: _hotels, onBook: _openHotelDeal),
                const SizedBox(height: 10),
                const _SectionTitle('Travel Partnerships'),
                const SizedBox(height: 6),
                const _PartnerRow(),
                const SizedBox(height: 7),
              ],
            ),
          ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _travelSearchCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Travel Search',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 7),
            Stack(
              children: [
                Column(
                  children: [
                    _FieldTile(
                      label: 'From',
                      value: source,
                      trailing: IconButton(
                        onPressed: _locating ? null : _locateMe,
                        icon: Icon(_locating
                            ? Icons.my_location_outlined
                            : Icons.gps_fixed),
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
                    const SizedBox(height: 7),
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
                  top: 44,
                  child: Material(
                    color: AppColors.cardBackground,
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
            const SizedBox(height: 7),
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
            const SizedBox(height: 7),
            _FieldTile(
              label: 'Passengers',
              value: '$passengers Passenger${passengers == 1 ? '' : 's'}',
              icon: Icons.group_outlined,
              onTap: () {
                showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  builder: (_) => Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Select passengers',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 7),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              onPressed: passengers <= 1
                                  ? null
                                  : () => setState(
                                      () => passengers = passengers - 1),
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text('$passengers',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w800)),
                            IconButton(
                              onPressed: passengers >= 6
                                  ? null
                                  : () => setState(
                                      () => passengers = passengers + 1),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text('Maximum 6 passengers per search'),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 6),
            SwitchListTile(
              value: bookingForWomen,
              onChanged: (value) => setState(() => bookingForWomen = value),
              activeThumbColor: AppColors.highlightTeal,
              title: const Text('Booking for women'),
              subtitle: const Text('Show safer boarding and travel options'),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ElevatedButton.icon(
                  onPressed: _findBuses,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent),
                  icon: const Icon(Icons.search_rounded),
                  label: const Text('Find Buses'),
                ),
              ),
            ),
            if (AppSession.recentRoutes.isNotEmpty) ...[
              const SizedBox(height: 7),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: AppSession.recentRoutes.map((route) {
                  final from = route['source'] ?? '';
                  final to = route['destination'] ?? '';
                  return ActionChip(
                    avatar: const Icon(Icons.route, size: 18),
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
          ],
        ),
      ),
    );
  }

  void _findBuses() {
    AppSession.source = source;
    AppSession.destination = destination;
    AppSession.journeyDate = date;
    AppSession.addRecentRoute(source, destination);
    context.push('/search-results');
  }

  Future<void> _loadHubData() async {
    try {
      final fetchedOffers = await _hubService.offers();
      final fetchedAds = await _hubService.ads();
      final fetchedHotels = await _hubService.hotels();
      if (!mounted) {
        return;
      }
      setState(() {
        _offers = fetchedOffers
            .map((raw) => Map<String, dynamic>.from(raw as Map))
            .toList();
        _ads = fetchedAds
            .map((raw) => Map<String, dynamic>.from(raw as Map))
            .toList();
        _hotels = fetchedHotels
            .map((raw) => Map<String, dynamic>.from(raw as Map))
            .toList();
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _offers = const [];
        _ads = const [];
        _hotels = const [];
      });
    }
  }

  void _onOfferTap(Map<String, dynamic> offer) {
    final title = offer['title']?.toString() ?? 'Offer';
    AppNotification.show(context,
        message: '$title applied. Search buses to continue.',
        type: NotificationType.success);
    _findBuses();
  }

  void _openAdDetails(Map<String, dynamic> ad) {
    final title = ad['business_name']?.toString() ?? 'Business Ad';
    final description = ad['ad_description']?.toString() ?? '';
    final location = ad['location']?.toString() ?? 'Transitra Network';
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(description),
            const SizedBox(height: 6),
            Text('Location: $location',
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  void _onServiceTap(_ServiceItem item) {
    if (item.title == 'Parcel & Logistics') {
      context.push('/parcel');
      return;
    }
    AppNotification.show(context,
        message: '${item.title} selected. Showing available buses.',
        type: NotificationType.info);
    _findBuses();
  }

  void _openHotelDeal(Map<String, dynamic> hotel) {
    final name = hotel['name']?.toString() ?? 'Hotel Partner';
    final location = hotel['location']?.toString() ?? 'City Center';
    final phone = hotel['contact_phone']?.toString() ?? 'Not provided';
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('Location: $location'),
            const SizedBox(height: 4),
            Text('Contact: $phone'),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  AppNotification.show(context,
                      message: 'Hotel booking initiated for $name',
                      type: NotificationType.success);
                },
                child: const Text('Book Stay'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openParcelBookingDialog() async {
    final ok = await ensureLoggedIn(context, actionLabel: 'parcel booking');
    if (!mounted || !ok) {
      return;
    }

    final senderCtrl = TextEditingController(text: AppSession.userName ?? '');
    final receiverCtrl = TextEditingController();
    final pickupCtrl = TextEditingController(text: source);
    final destinationCtrl = TextEditingController(text: destination);
    final weightCtrl = TextEditingController(text: '2');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Book Parcel'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: senderCtrl,
                  decoration: const InputDecoration(labelText: 'Sender Name')),
              const SizedBox(height: 6),
              TextField(
                  controller: receiverCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Receiver Name')),
              const SizedBox(height: 6),
              TextField(
                  controller: pickupCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Pickup Location')),
              const SizedBox(height: 6),
              TextField(
                  controller: destinationCtrl,
                  decoration: const InputDecoration(labelText: 'Destination')),
              const SizedBox(height: 6),
              TextField(
                  controller: weightCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Weight (kg)')),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Submit')),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    try {
      final token = AppSession.userToken;
      if (token == null) {
        throw Exception('Please login first');
      }
      final weight = double.tryParse(weightCtrl.text.trim()) ?? 0;
      final estimate = await _parcelService.estimatePricing(
        weightKg: weight,
        pickupLocation: pickupCtrl.text.trim(),
        destinationLocation: destinationCtrl.text.trim(),
      );
      final booking = await _parcelService.bookParcel(
        token: token,
        senderName: senderCtrl.text.trim(),
        receiverName: receiverCtrl.text.trim(),
        pickupLocation: pickupCtrl.text.trim(),
        destinationLocation: destinationCtrl.text.trim(),
        weightKg: weight,
        busRoute: estimate['busRoute']?.toString(),
        price: (estimate['estimatedPrice'] as num?)?.toDouble(),
      );
      if (!mounted) {
        return;
      }
      final parcelId = booking['parcel_id']?.toString() ?? 'N/A';
      AppNotification.show(context,
          message: 'Parcel booked successfully. ID: $parcelId',
          type: NotificationType.success);
    } catch (error) {
      if (!mounted) {
        return;
      }
      AppNotification.show(context,
          message: 'Parcel booking failed: $error',
          type: NotificationType.error);
    }
  }

  Future<void> _openParcelTrackDialog() async {
    final controller = TextEditingController();
    final parcelId = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Track Shipment'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Parcel ID'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, controller.text.trim()),
              child: const Text('Track')),
        ],
      ),
    );

    if (parcelId == null || parcelId.isEmpty || !mounted) {
      return;
    }

    try {
      final result = await _parcelService.trackParcel(parcelId);
      if (!mounted) {
        return;
      }
      final status = result['tracking_status']?.toString() ?? 'unknown';
      AppNotification.show(context,
          message: 'Parcel $parcelId status: $status',
          type: NotificationType.info);
    } catch (error) {
      if (!mounted) {
        return;
      }
      AppNotification.show(context,
          message: 'Tracking failed: $error',
          type: NotificationType.error);
    }
  }

  Future<void> _locateMe() async {
    setState(() => _locating = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        _showLocateMessage('Location services are disabled',
            type: NotificationType.warning);
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showLocateMessage('Location permission denied',
            type: NotificationType.warning);
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      final nearest =
          _nearestPopularCity(position.latitude, position.longitude);
      setState(() => source = nearest);
      _showLocateMessage('Detected nearest city: $nearest');
    } catch (_) {
      _showLocateMessage(
          'Could not detect location, please choose city manually',
          type: NotificationType.warning);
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
      'Karimnagar': [18.4386, 79.1288],
      'Nizamabad': [18.6725, 78.0941],
      'Adilabad': [19.6728, 78.5333],
    };

    String bestCity = 'Hyderabad';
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

  void _showLocateMessage(String text,
      {NotificationType type = NotificationType.info}) {
    if (!mounted) {
      return;
    }
    AppNotification.show(context, message: text, type: type);
  }
}

class _ModeTabs extends StatelessWidget {
  const _ModeTabs();

  @override
  Widget build(BuildContext context) {
    const tabs = ['Buses', 'Parcel', 'Hotels'];
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (_, index) {
          return ChoiceChip(
            selected: index == 0,
            label: Text(tabs[index]),
            labelStyle: TextStyle(
              color: index == 0 ? Colors.white : AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
            backgroundColor: AppColors.cardBackground,
            selectedColor: AppColors.primaryNavy,
            side: BorderSide.none,
            onSelected: (_) {
              if (tabs[index] == 'Parcel') {
                context.push('/parcel');
                return;
              }
              if (tabs[index] == 'Hotels') {
                AppNotification.show(context,
                    message: 'Open Hotel Deals section below',
                    type: NotificationType.info);
                return;
              }
            },
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 6),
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

  const _FieldTile({
    required this.label,
    required this.value,
    this.icon = Icons.location_on_outlined,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryNavy),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(color: AppColors.textSecondary)),
                  Text(value,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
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

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7),
            gradient: const LinearGradient(
              colors: [Color(0xFF0B1B5C), Color(0xFF1E40AF)],
            ),
          ),
          child: const Icon(Icons.auto_awesome, color: Colors.white, size: 13),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 0.2),
        ),
      ],
    );
  }
}

class _UpdatedFeaturesStrip extends StatelessWidget {
  const _UpdatedFeaturesStrip();

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        'Journey Intelligence',
        'Assurance + crowd insights',
        Icons.insights_outlined,
        const Color(0xFF2563EB),
        '/bus-list',
      ),
      (
        'Smart Seat + Waitlist',
        'Suggest + join waitlist',
        Icons.event_seat_outlined,
        const Color(0xFF0F766E),
        '/seat-selection',
      ),
      (
        'Live Tracking + SOS',
        'Emergency button enabled',
        Icons.sos_outlined,
        const Color(0xFFB45309),
        '/tracking',
      ),
      (
        'Admin Control Center',
        'Emergency + waitlist ops',
        Icons.admin_panel_settings_outlined,
        const Color(0xFF7C3AED),
        '/admin-login',
      ),
      (
        'Top 13 Strong Points',
        'Transport intelligence blueprint',
        Icons.auto_graph_outlined,
        const Color(0xFF1E40AF),
        '/transport-intelligence',
      ),
    ];

    return SizedBox(
      height: 126,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          return SizedBox(
            width: 220,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFFFFF), Color(0xFFF2F7FF)],
                ),
                border: Border.all(color: const Color(0xFFDCE8FF)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x160F172A),
                    blurRadius: 16,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => context.push(item.$5),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: item.$4.withAlpha(30),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(item.$3, size: 18, color: item.$4),
                      ),
                      const SizedBox(height: 8),
                      Text(item.$1,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                      const SizedBox(height: 2),
                      Text(item.$2,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          )),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ).animate().fadeIn(delay: 120.ms, duration: 360.ms).slideY(begin: 0.05, end: 0);
  }
}

class _LuxuryBackground extends StatelessWidget {
  const _LuxuryBackground();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF7FAFF), Color(0xFFEFF4FF), Color(0xFFF6FAFF)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 80,
            right: -70,
            child: Container(
              width: 210,
              height: 210,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x333B82F6), Color(0x003B82F6)],
                ),
              ),
            ),
          ),
          Positioned(
            top: 420,
            left: -80,
            child: Container(
              width: 220,
              height: 220,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x22E8A523), Color(0x00E8A523)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _GlassPanel({required this.child, this.padding = const EdgeInsets.all(12)});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.white.withAlpha(24),
            border: Border.all(color: Colors.white.withAlpha(56)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _ServiceGrid extends StatelessWidget {
  final ValueChanged<_ServiceItem> onSelect;

  const _ServiceGrid({required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final services = [
      _ServiceItem(
        title: 'State Bus Services',
        subtitle: 'Reliable daily travel',
        icon: Icons.directions_bus_filled_outlined,
        colors: const [AppColors.primaryNavy, AppColors.skyBlue],
      ),
      _ServiceItem(
        title: 'District Bus Services',
        subtitle: 'Connect local towns',
        icon: Icons.route_outlined,
        colors: const [AppColors.primaryNavy, AppColors.accentGold],
      ),
      _ServiceItem(
        title: 'Inter City Express',
        subtitle: 'Fast and frequent',
        icon: Icons.speed_outlined,
        colors: const [AppColors.primaryNavy, AppColors.skyBlue],
      ),
      _ServiceItem(
        title: 'Metro Deluxe Buses',
        subtitle: 'Premium comfort rides',
        icon: Icons.airline_seat_recline_extra_outlined,
        colors: const [AppColors.skyBlue, AppColors.travelBlue],
      ),
      _ServiceItem(
        title: 'Inter State Buses',
        subtitle: 'Cross-border journeys',
        icon: Icons.map_outlined,
        colors: const [AppColors.primaryNavy, AppColors.accentGold],
      ),
      _ServiceItem(
        title: 'Parcel & Logistics',
        subtitle: 'Send cargo via buses',
        icon: Icons.local_shipping_outlined,
        colors: const [AppColors.primaryNavy, AppColors.skyBlue],
      ),
    ];

    return GridView.builder(
      itemCount: services.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.25,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemBuilder: (_, index) {
        final item = services[index];
        return _AnimatedServiceCard(item: item, onTap: () => onSelect(item));
      },
    );
  }
}

class _AnimatedServiceCard extends StatefulWidget {
  final _ServiceItem item;
  final VoidCallback onTap;

  const _AnimatedServiceCard({required this.item, required this.onTap});

  @override
  State<_AnimatedServiceCard> createState() => _AnimatedServiceCardState();
}

class _AnimatedServiceCardState extends State<_AnimatedServiceCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      child: AnimatedScale(
        duration: const Duration(milliseconds: 160),
        scale: _pressed ? 0.97 : 1,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(colors: widget.item.colors),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x17000000),
                  blurRadius: 10,
                  offset: Offset(0, 4)),
            ],
          ),
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: const Color(0x33FFFFFF),
                child: Icon(widget.item.icon, color: Colors.white),
              ),
              const Spacer(),
              Text(widget.item.title,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(widget.item.subtitle,
                  style:
                      const TextStyle(color: Color(0xE6FFFFFF), fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfferCarousel extends StatelessWidget {
  final List<Map<String, dynamic>> offers;
  final ValueChanged<Map<String, dynamic>> onOfferTap;

  const _OfferCarousel({required this.offers, required this.onOfferTap});

  @override
  Widget build(BuildContext context) {
    final cards = offers.isNotEmpty
        ? offers
        : const [
            {
              'title': 'Weekend Travel Discount',
              'description': 'Save up to 20% on selected routes',
              'start_color': '#4A90E2',
              'end_color': '#56CCF2',
            },
            {
              'title': 'Festival Cashback',
              'description': 'Get INR 100 wallet cashback on return trips',
              'start_color': '#F2994A',
              'end_color': '#F2C94C',
            },
            {
              'title': 'Early Booking Offer',
              'description': 'Extra rewards for booking 5+ days in advance',
              'start_color': '#6C5CE7',
              'end_color': '#A29BFE',
            },
          ];

    return SizedBox(
      height: 148,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cards.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final offer = cards[i];
          final gradientColors = _offerPalette(i);
          return Container(
            width: 260,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(colors: gradientColors)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  i == 1 ? Icons.stars_rounded : Icons.directions_bus_filled,
                  color: Colors.white,
                ),
                const SizedBox(height: 6),
                Text(offer['title']?.toString() ?? 'Offer',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(offer['description']?.toString() ?? '',
                    style: const TextStyle(color: Color(0xF2FFFFFF)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const Spacer(),
                SizedBox(
                  height: 30,
                  child: ElevatedButton(
                    onPressed: () => onOfferTap(offer),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentGold,
                      foregroundColor: AppColors.primaryNavy,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text('Book Now'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ParcelCard extends StatelessWidget {
  final VoidCallback onBook;
  final VoidCallback onTrack;

  const _ParcelCard({required this.onBook, required this.onTrack});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE8D6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.inventory_2_outlined,
                      color: AppColors.parcelOrange),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Parcel & Cargo Services',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Monetize cargo capacity by sending and tracking shipments through the Transitra route network.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                Expanded(
                    child: ElevatedButton(
                        onPressed: onBook, child: const Text('Book Parcel'))),
                const SizedBox(width: 6),
                Expanded(
                    child: OutlinedButton(
                        onPressed: onTrack,
                        child: const Text('Track Shipment'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BusinessAdsSection extends StatelessWidget {
  final List<Map<String, dynamic>> ads;
  final ValueChanged<Map<String, dynamic>> onExplore;

  const _BusinessAdsSection({required this.ads, required this.onExplore});

  @override
  Widget build(BuildContext context) {
    final cards = ads.isNotEmpty
        ? ads
        : const [
            {
              'business_name': 'Highway Restaurant',
              'ad_description': 'Fresh meals near major boarding points',
              'business_type': 'Restaurant',
            },
            {
              'business_name': 'Budget Hotels',
              'ad_description': 'Stay offers around bus stands',
              'business_type': 'Hotel',
            },
            {
              'business_name': 'City Taxi Partner',
              'ad_description': 'Last-mile rides from drop points',
              'business_type': 'Taxi',
            },
          ];

    return Column(
      children: cards.map(
        (raw) {
          final item = Map<String, dynamic>.from(raw);
          final type = (item['business_type'] ?? '').toString().toLowerCase();
          final icon = type == 'restaurant'
              ? Icons.restaurant_outlined
              : type == 'hotel'
                  ? Icons.hotel_outlined
                  : type == 'taxi'
                      ? Icons.local_taxi_outlined
                      : Icons.storefront_outlined;

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xFFE8F1FD),
                child: Icon(icon, color: AppColors.skyBlue),
              ),
              title: Text(item['business_name']?.toString() ?? 'Business',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(item['ad_description']?.toString() ?? ''),
              trailing: TextButton(
                  onPressed: () => onExplore(item),
                  child: const Text('Explore')),
            ),
          );
        },
      ).toList(),
    );
  }
}

class _PartnerRow extends StatelessWidget {
  const _PartnerRow();

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Hotels', Icons.hotel_class_outlined),
      ('Airport Link', Icons.flight_takeoff_outlined),
      ('Food Deals', Icons.local_dining_outlined),
      ('Wallet+', Icons.account_balance_wallet_outlined),
    ];

    const colors = [
      AppColors.skyBlue,
      AppColors.travelBlue,
      AppColors.accentGold,
      AppColors.accentGold,
    ];

    return Row(
      children: List.generate(items.length, (index) {
        final entry = items[index];
        return Expanded(
          child: Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                if (entry.$1 == 'Wallet+') {
                  context.push('/wallet');
                  return;
                }
                if (entry.$1 == 'Hotels') {
                  AppNotification.show(context,
                      message: 'Scroll to Hotel Deals and book your stay',
                      type: NotificationType.info);
                  return;
                }
                AppNotification.show(context,
                    message: '${entry.$1} offers are active now',
                    type: NotificationType.info);
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                child: Column(
                  children: [
                    Icon(entry.$2, color: colors[index]),
                    const SizedBox(height: 6),
                    Text(entry.$1,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _HotelDealsSection extends StatelessWidget {
  final List<Map<String, dynamic>> hotels;
  final ValueChanged<Map<String, dynamic>> onBook;

  const _HotelDealsSection({required this.hotels, required this.onBook});

  @override
  Widget build(BuildContext context) {
    final cards = hotels.isNotEmpty
        ? hotels
        : const [
            {
              'name': 'Metro Grand Inn',
              'location': 'Hyderabad',
              'description': 'Instant check-in for overnight travelers.',
              'contact_phone': '+91-9000001111',
            },
            {
              'name': 'City Budget Hotels',
              'location': 'Warangal',
              'description': 'Affordable and verified stays near bus hubs.',
              'contact_phone': '+91-9000002222',
            },
          ];

    return Column(
      children: cards.map((hotel) {
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFEAF0FF),
              child: Icon(Icons.hotel_outlined, color: AppColors.royalViolet),
            ),
            title: Text(hotel['name']?.toString() ?? 'Hotel Partner',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(
              '${hotel['location'] ?? ''} | ${hotel['description'] ?? ''}',
            ),
            trailing: TextButton(
              onPressed: () => onBook(hotel),
              child: const Text('Book'),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ServiceItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;

  const _ServiceItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
  });
}

List<Color> _offerPalette(int index) {
  switch (index % 3) {
    case 1:
      return const [AppColors.primaryNavy, AppColors.accentGold];
    case 2:
      return const [AppColors.skyBlue, AppColors.primaryNavy];
    default:
      return const [AppColors.primaryNavy, AppColors.skyBlue];
  }
}
