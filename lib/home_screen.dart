import 'package:flutter/material.dart';
import 'package:bus_ticketing_app/l10n/app_localizations.dart';
import 'package:bus_ticketing_app/bus_list_screen.dart';
import 'package:bus_ticketing_app/models/bus_stop.dart';
import 'package:bus_ticketing_app/services/stop_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'dart:math' show cos, sqrt, asin;
import 'package:bus_ticketing_app/jio_locator_screen.dart';
import 'package:bus_ticketing_app/services/weather_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _sourceController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _selectedBusType = 'All';
  RangeValues _priceRange = const RangeValues(0, 2000);

  List<BusStop> _allStops = [];
  bool _isLoadingStops = true;
  Map<String, dynamic>? _weatherData;
  final WeatherService _weatherService = WeatherService();

  @override
  void initState() {
    super.initState();
    _fetchStops();
    _fetchWeather();
  }

  Future<void> _fetchWeather() async {
    final weather = await _weatherService.getDestinationWeather('Bangalore');
    if (mounted) {
      setState(() => _weatherData = weather);
    }
  }

  Future<void> _fetchStops() async {
    if (!mounted) return;
    setState(() => _isLoadingStops = true);
    
    // Show a message if it takes too long (server waking up)
    Future.delayed(const Duration(seconds: 10), () {
      if (_isLoadingStops && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.serverWakingUp),
            duration: const Duration(seconds: 15),
          ),
        );
      }
    });

    try {
      final stops = await StopService().fetchStops();
      if (!mounted) return;
      setState(() {
        _allStops = stops..sort((a, b) {
          return a.stopName.compareTo(b.stopName);
        });
        _isLoadingStops = false;
      });
    } catch (e) {
      debugPrint('Error fetching stops: $e');
      if (!mounted) return;
      
      String message = 'Error fetching stops: $e';
      if (e.toString().contains('TimeoutException') || e.toString().contains('Exception: Server error')) {
        message = AppLocalizations.of(context)!.serverTakingTooLong;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(
            label: AppLocalizations.of(context)!.retry,
            onPressed: _fetchStops,
          ),
        ),
      );

      setState(() {
        _allStops = [];
        _isLoadingStops = false;
      });
    }
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    var p = 0.017453292519943295;
    var c = cos;
    var a = 0.5 - c((lat2 - lat1) * p) / 2 + 
          c(lat1 * p) * c(lat2 * p) * 
          (1 - c((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a)); // 2 * R; R = 6371 km
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.locationServicesDisabled)),
      );
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.locationPermissionsDenied)),
        );
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.locationPermissionsPermanentlyDenied)),
      );
      return;
    } 

    setState(() => _isLoadingStops = true);
    
    try {
      Position position = await Geolocator.getCurrentPosition();
      
      if (_allStops.isEmpty) {
        await _fetchStops();
      }

      if (_allStops.isNotEmpty) {
        BusStop? nearestStop;
        double minDistance = double.infinity;

        for (var stop in _allStops) {
          double distance = _calculateDistance(
            position.latitude, 
            position.longitude, 
            stop.latitude, 
            stop.longitude
          );
          if (distance < minDistance) {
            minDistance = distance;
            nearestStop = stop;
          }
        }

        if (nearestStop != null) {
          setState(() {
            _sourceController.text = nearestStop!.stopName;
          });
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context)!.foundNearestStop(nearestStop.stopName))),
          );
        }
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error getting location: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoadingStops = false);
    }
  }

  @override
  void dispose() {
    _sourceController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  void _listen(TextEditingController controller) async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (val) => debugPrint('onStatus: $val'),
        onError: (val) => debugPrint('onError: $val'),
      );
      if (available) {
        setState(() => _isListening = true);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.listening),
              duration: const Duration(seconds: 2),
            ),
          );
        }
        _speech.listen(
          onResult: (val) => setState(() {
            controller.text = val.recognizedWords;
            if (val.hasConfidenceRating && val.confidence > 0) {
              // Optionally do something with confidence
            }
          }),
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      key: const ValueKey('home_scaffold'),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120.0,
            floating: false,
            pinned: true,
            backgroundColor: colorScheme.primary,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                AppLocalizations.of(context)!.busTicketing,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colorScheme.primary, colorScheme.primary.withValues(alpha: 0.8)],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.person_outline, color: Colors.white),
                onPressed: () => Navigator.pushNamed(context, '/userProfile'),
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.welcomeMessage,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    elevation: 4,
                    shadowColor: Colors.black26,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          if (_isLoadingStops)
                            const Center(child: CircularProgressIndicator())
                          else ...[
                            LocationField(
                              controller: _sourceController,
                              label: AppLocalizations.of(context)!.from,
                              icon: Icons.my_location_rounded,
                              iconColor: colorScheme.primary,
                              allStops: _allStops,
                              onVoiceSearch: () => _listen(_sourceController),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.gps_fixed_rounded, size: 20),
                                onPressed: _getCurrentLocation,
                                color: colorScheme.primary,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8.0),
                              child: Row(
                                children: [
                                  const Expanded(child: Divider()),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                    child: Icon(Icons.swap_vert_rounded, color: colorScheme.primary),
                                  ),
                                  const Expanded(child: Divider()),
                                ],
                              ),
                            ),
                            LocationField(
                              controller: _destinationController,
                              label: AppLocalizations.of(context)!.to,
                              icon: Icons.location_on_rounded,
                              iconColor: colorScheme.primary,
                              allStops: _allStops,
                              onVoiceSearch: () => _listen(_destinationController),
                            ),
                          ],
                          const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                onPressed: () {
                                  final source = _sourceController.text;
                                  final destination = _destinationController.text;
                                  if (source.isNotEmpty && destination.isNotEmpty) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => BusListScreen(
                                          origin: source,
                                          destination: destination,
                                          date: "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}",
                                          busType: _selectedBusType == 'All' ? null : _selectedBusType,
                                          minPrice: _priceRange.start,
                                          maxPrice: _priceRange.end,
                                        ),
                                      ),
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(AppLocalizations.of(context)!.selectSourceDest)),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: colorScheme.primary,
                                  foregroundColor: colorScheme.onPrimary,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  elevation: 0,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.search_rounded),
                                    const SizedBox(width: 12),
                                    Text(AppLocalizations.of(context)!.searchBuses, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildAITip(colorScheme),
                    const SizedBox(height: 24),
                    _buildAdvancedFilters(colorScheme),
                    const SizedBox(height: 32),
                  Text(
                    AppLocalizations.of(context)!.quickActions,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 4,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 8,
                      children: [
                        _buildQuickAction(Icons.history_rounded, AppLocalizations.of(context)!.history, () => Navigator.pushNamed(context, '/bookingHistory'), colorScheme),
                        _buildQuickAction(Icons.gps_fixed_rounded, AppLocalizations.of(context)!.tracker, () => Navigator.pushNamed(context, '/tracker'), colorScheme, color: Colors.blue),
                        _buildQuickAction(Icons.local_shipping_rounded, AppLocalizations.of(context)!.parcels, () => Navigator.pushNamed(context, '/parcelBooking'), colorScheme, color: Colors.green),
                        _buildQuickAction(Icons.map_outlined, AppLocalizations.of(context)!.liveMap, () => Navigator.pushNamed(context, '/map'), colorScheme, color: Colors.red),
                        _buildQuickAction(Icons.account_balance_wallet_rounded, AppLocalizations.of(context)!.wallet, () => Navigator.pushNamed(context, '/wallet'), colorScheme, color: Colors.indigo),
                        _buildQuickAction(Icons.confirmation_number_outlined, AppLocalizations.of(context)!.offers_label, () => Navigator.pushNamed(context, '/offers'), colorScheme, color: Colors.orange),
                        _buildQuickAction(Icons.security_rounded, AppLocalizations.of(context)!.safety, () => Navigator.pushNamed(context, '/safety'), colorScheme, color: Colors.teal),
                        _buildQuickAction(Icons.support_agent_rounded, AppLocalizations.of(context)!.support, () => Navigator.pushNamed(context, '/chat'), colorScheme, color: Colors.purple),
                      ],
                    ),
                    const SizedBox(height: 32),
                    _buildPopularRoutes(colorScheme),
                    const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'jio_locator',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const JioLocatorScreen()),
              );
            },
            backgroundColor: const Color(0xFF0054A6),
            tooltip: AppLocalizations.of(context)!.jioLocator,
            child: const Icon(Icons.map_outlined, color: Colors.white),
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            heroTag: 'voice_search',
            onPressed: () => _listen(_sourceController),
            backgroundColor: _isListening ? Colors.red : Theme.of(context).colorScheme.primary,
            child: Icon(_isListening ? Icons.mic : Icons.mic_none, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularRoutes(ColorScheme colorScheme) {
    final routes = [
      {'route': 'Hyderabad to Bangalore', 'price': '₹899', 'image': Icons.location_city_rounded},
      {'route': 'Mumbai to Pune', 'price': '₹450', 'image': Icons.beach_access_rounded},
      {'route': 'Delhi to Jaipur', 'price': '₹650', 'image': Icons.fort_rounded},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context)!.popularRoutes,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(AppLocalizations.of(context)!.seeAll, style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: routes.length,
            itemBuilder: (context, index) {
              final route = routes[index];
              return Container(
                width: 200,
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(route['image'] as IconData, color: colorScheme.primary.withValues(alpha: 0.7), size: 32),
                      const Spacer(),
                      Text(
                        route['route'] as String,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppLocalizations.of(context)!.startingFrom(route['price'] as String),
                        style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.w900, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAdvancedFilters(ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.tune_rounded, size: 20, color: colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              AppLocalizations.of(context)!.advancedFilters,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.busType,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildTypeChip('All', AppLocalizations.of(context)!.all, colorScheme),
                      _buildTypeChip('Sleeper', AppLocalizations.of(context)!.sleeper, colorScheme),
                      _buildTypeChip('AC', AppLocalizations.of(context)!.ac, colorScheme),
                      _buildTypeChip('Non-AC', AppLocalizations.of(context)!.nonAc, colorScheme),
                      _buildTypeChip('Luxury', AppLocalizations.of(context)!.luxury, colorScheme),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.priceRange,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                    Text(
                      '₹${_priceRange.start.round()} - ₹${_priceRange.end.round()}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                RangeSlider(
                  values: _priceRange,
                  min: 0,
                  max: 2000,
                  divisions: 20,
                  activeColor: colorScheme.primary,
                  inactiveColor: colorScheme.primary.withValues(alpha: 0.1),
                  onChanged: (values) {
                    setState(() => _priceRange = values);
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTypeChip(String type, String label, ColorScheme colorScheme) {
    bool isSelected = _selectedBusType == type;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) setState(() => _selectedBusType = type);
        },
        selectedColor: colorScheme.primary.withValues(alpha: 0.2),
        labelStyle: TextStyle(
          color: isSelected ? colorScheme.primary : colorScheme.onSurface,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? colorScheme.primary : Colors.transparent,
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAction(IconData icon, String label, VoidCallback onTap, ColorScheme colorScheme, {Color? color}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (color ?? colorScheme.primary).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color ?? colorScheme.primary, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAITip(ColorScheme colorScheme) {
    final l10n = AppLocalizations.of(context)!;
    String insightText = l10n.aiTipDefault;
    String recommendation = l10n.aiRecommendationDefault;
    IconData insightIcon = Icons.auto_awesome_rounded;
    Color insightColor = colorScheme.primary;

    if (_weatherData != null) {
      final temp = _weatherData!['temp'];
      final condition = _weatherData!['condition'];
      final traffic = _weatherData!['traffic'] ?? 'Moderate';
      final event = _weatherData!['event'] ?? 'None';
      
      if (condition.toString().toLowerCase().contains('rain')) {
        insightText = l10n.aiTipRainy(traffic.toString());
        recommendation = l10n.aiRecommendationRainy;
        insightIcon = Icons.umbrella_rounded;
        insightColor = Colors.blue;
      } else if (traffic == 'Heavy') {
        insightText = l10n.aiTipHeavyTraffic(event.toString());
        recommendation = l10n.aiRecommendationHeavyTraffic;
        insightIcon = Icons.traffic_rounded;
        insightColor = Colors.redAccent;
      } else if (temp > 30) {
        insightText = l10n.aiTipHot(temp.toString(), traffic.toString());
        recommendation = l10n.aiRecommendationHot;
        insightIcon = Icons.thermostat_rounded;
        insightColor = Colors.orange;
      } else {
        String eventMessage = event != 'None' ? 'Event: $event' : 'Perfect for travel!';
        // Since we don't have a localized event message yet, we might want to keep it simple or add more keys.
        // For now, let's use a localized version of the perfect tip.
        insightText = l10n.aiTipPerfect(
          'Bangalore',
          condition.toString(),
          eventMessage,
          temp.toString(),
          traffic.toString(),
        );
        recommendation = l10n.aiRecommendationPerfect;
        if (condition.toString().toLowerCase().contains('cloudy')) insightIcon = Icons.cloud_rounded;
      }
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [insightColor, insightColor.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: insightColor.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(insightIcon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.aiTravelInsight,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            insightText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              recommendation,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class LocationField extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color iconColor;
  final TextEditingController controller;
  final List<BusStop> allStops;
  final Widget? suffixIcon;
  final VoidCallback? onVoiceSearch;

  const LocationField({
    super.key,
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.controller,
    required this.allStops,
    this.suffixIcon,
    this.onVoiceSearch,
  });

  @override
  State<LocationField> createState() => _LocationFieldState();
}

class _LocationFieldState extends State<LocationField> {
  @override
  Widget build(BuildContext context) {
    return Autocomplete<String>(
      key: ValueKey('autocomplete_${widget.label}'),
      optionsBuilder: (TextEditingValue textEditingValue) {
        if (textEditingValue.text.isEmpty) {
          return const Iterable<String>.empty();
        }
        return widget.allStops
            .where((stop) => stop.stopName.toLowerCase().contains(textEditingValue.text.toLowerCase()))
            .map((stop) => stop.stopName)
            .toSet()
            .toList();
      },
      onSelected: (String selection) {
        widget.controller.text = selection;
      },
      fieldViewBuilder: (context, fieldController, focusNode, onFieldSubmitted) {
        final colorScheme = Theme.of(context).colorScheme;
        // Initial sync
        if (widget.controller.text.isNotEmpty && fieldController.text.isEmpty) {
          fieldController.text = widget.controller.text;
        }

        return TextField(
          controller: fieldController,
          focusNode: focusNode,
          onChanged: (value) {
            widget.controller.text = value;
          },
          style: TextStyle(color: colorScheme.onSurface),
          decoration: InputDecoration(
            labelText: widget.label,
            labelStyle: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.6), fontSize: 14, fontWeight: FontWeight.w500),
            prefixIcon: Icon(widget.icon, color: widget.iconColor, size: 22),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.onVoiceSearch != null)
                  IconButton(
                    icon: Icon(Icons.mic_rounded, size: 20, color: colorScheme.primary),
                    onPressed: widget.onVoiceSearch,
                  ),
                if (widget.suffixIcon != null) widget.suffixIcon!,
              ],
            ),
            filled: true,
            fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
            ),
          ),
        );
      },
    );
  }
}