import 'package:flutter/material.dart';
import 'package:bus_ticketing_app/l10n/app_localizations.dart';
import 'package:bus_ticketing_app/models/booking.dart';
import 'package:bus_ticketing_app/services/booking_service.dart';
import 'package:bus_ticketing_app/services/bus_service.dart';
import 'package:bus_ticketing_app/models/bus.dart';
import 'package:bus_ticketing_app/live_tracking_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BusTrackerScreen extends StatefulWidget {
  const BusTrackerScreen({super.key});

  @override
  State<BusTrackerScreen> createState() => _BusTrackerScreenState();
}

class _BusTrackerScreenState extends State<BusTrackerScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Booking> _bookings = [];
  List<Bus> _searchResults = [];
  bool _isLoading = false;
  String? _token;

  @override
  void initState() {
    super.initState();
    _loadBookings();
    
    // Check for arguments (bus number) passed from other screens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args != null && args is String && args.isNotEmpty) {
        _searchController.text = args;
        _searchBus(args);
      }
    });
  }

  Future<void> _loadBookings() async {
    setState(() => _isLoading = true);
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('jwt_token');
      if (_token != null) {
        final bookings = await BookingService().fetchBookingHistory(_token!);
        setState(() {
          _bookings = bookings.where((b) => b.status == 'PAID' || b.status == 'PENDING').toList();
        });
      }
    } catch (e) {
      debugPrint('Error loading bookings: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _searchBus(String query) async {
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }

    setState(() => _isLoading = true);
    try {
      // Mocking a search or using BusService to find buses by number
      // In a real app, you'd have an endpoint like /api/buses/search?number=...
      final allBuses = await BusService().fetchBuses();
      setState(() {
        _searchResults = allBuses.where((bus) => 
          bus.busNumber.toLowerCase().contains(query.toLowerCase())
        ).toList();
      });
    } catch (e) {
      debugPrint('Error searching bus: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.busTracker),
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.enterBusNumber,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _searchBus('');
                  },
                ),
              ),
              onChanged: _searchBus,
            ),
          ),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_searchController.text.isNotEmpty)
            Expanded(
              child: ListView.builder(
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  final bus = _searchResults[index];
                  return ListTile(
                    leading: const Icon(Icons.directions_bus, color: Colors.blue),
                    title: Text(l10n.busLabel(bus.busNumber)),
                    subtitle: Text(l10n.typeLabel(bus.busType)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LiveTrackingScreen(bus: bus),
                        ),
                      );
                    },
                  );
                },
              ),
            )
          else
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Text(
                      l10n.recentBookings,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (_bookings.isEmpty)
                    Expanded(
                      child: Center(
                        child: Text(l10n.noActiveBookings),
                      ),
                    )
                  else
                    Expanded(
                      child: ListView.builder(
                        itemCount: _bookings.length,
                        itemBuilder: (context, index) {
                          final booking = _bookings[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: ListTile(
                              leading: const CircleAvatar(
                                child: Icon(Icons.location_on),
                              ),
                              title: Text(booking.route),
                              subtitle: Text('${l10n.busLabel(booking.busNumber)}\n${l10n.dateLabelWithParam(booking.bookingDate)}'),
                              isThreeLine: true,
                              trailing: ElevatedButton(
                                onPressed: () async {
                                  final navigator = Navigator.of(context);
                                  final scaffoldMessenger = ScaffoldMessenger.of(context);
                                  // We need the Bus object to track it
                                  // Fetching the bus details by ID
                                  try {
                                    final buses = await BusService().fetchBuses();
                                    final bus = buses.firstWhere((b) => b.id == booking.busId);
                                    if (!mounted) return;
                                    navigator.push(
                                      MaterialPageRoute(
                                        builder: (context) => LiveTrackingScreen(bus: bus),
                                      ),
                                    );
                                  } catch (e) {
                                    if (!mounted) return;
                                    scaffoldMessenger.showSnackBar(
                                      SnackBar(content: Text(l10n.errorLoadBus(e.toString()))),
                                    );
                                  }
                                },
                                child: Text(l10n.track),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
