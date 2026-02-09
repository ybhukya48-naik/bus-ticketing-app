import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:bus_ticketing_app/models/bus.dart';
import 'package:bus_ticketing_app/services/weather_service.dart';
import 'package:bus_ticketing_app/l10n/app_localizations.dart';

class TicketScreen extends StatelessWidget {
  final String bookingId;
  final Bus bus;
  final List<String> selectedSeats;
  final String date;
  final double totalAmount;

  const TicketScreen({
    super.key,
    required this.bookingId,
    required this.bus,
    required this.selectedSeats,
    required this.date,
    required this.totalAmount,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.primary,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.eTicket, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildTicketCard(context, colorScheme),
            const SizedBox(height: 32),
            _buildSafetyInstructions(context, colorScheme),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: colorScheme.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(AppLocalizations.of(context)!.backToHome, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketCard(BuildContext context, ColorScheme colorScheme) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildRouteInfo(l10n.originLabel, bus.route.split(' to ')[0]),
                    Icon(Icons.directions_bus_rounded, color: colorScheme.primary, size: 24),
                    _buildRouteInfo(l10n.destinationLabel, bus.route.contains(' to ') ? bus.route.split(' to ')[1] : l10n.unknown),
                  ],
                ),
                const SizedBox(height: 24),
                // Weather Info
                FutureBuilder<Map<String, dynamic>>(
                  future: WeatherService().getDestinationWeather(
                    bus.route.contains(' to ') ? bus.route.split(' to ')[1] : l10n.destination
                  ),
                  builder: (context, snapshot) {
                    final weather = snapshot.data;
                    final isLoading = snapshot.connectionState == ConnectionState.waiting;
                    
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.blue.withValues(alpha: 0.1)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            weather?['icon'] == 'cloudy' ? Icons.cloud_queue_rounded : Icons.wb_sunny_rounded,
                            color: Colors.blue,
                            size: 24
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.destinationWeather,
                                  style: const TextStyle(fontSize: 10, color: Colors.blue, fontWeight: FontWeight.bold),
                                ),
                                isLoading 
                                  ? const SizedBox(
                                      height: 14, 
                                      width: 14, 
                                      child: CircularProgressIndicator(strokeWidth: 2)
                                    )
                                  : Text(
                                      l10n.weatherInCity(
                                        weather?['condition']?.toString() ?? '',
                                        (weather?['temp'] ?? 0.0).toDouble().toInt().toString(),
                                        bus.route.contains(' to ') ? bus.route.split(' to ')[1] : l10n.destination
                                      ),
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87),
                                    ),
                              ],
                            ),
                          ),
                          if (!isLoading)
                            Text(
                              '${l10n.highTemp}: ${weather?['high']}° ${l10n.lowTemp}: ${weather?['low']}°',
                              style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
                            ),
                        ],
                      ),
                    );
                  }
                ),
                const SizedBox(height: 24),
                const Divider(height: 1),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildDetail(l10n.dateLabel, date),
                    _buildDetail(l10n.timeLabel, '09:00 AM'), // Placeholder time
                    _buildDetail(l10n.busNoLabel, bus.busNumber),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildDetail(l10n.seatsHeader, selectedSeats.join(', ')),
                    _buildDetail(l10n.priceLabel, '₹$totalAmount'),
                    _buildDetail(l10n.statusLabel, l10n.confirmed, color: Colors.green),
                  ],
                ),
              ],
            ),
          ),
          _buildTicketCutter(),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  l10n.scanForBoarding,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 16),
                QrImageView(
                  data: 'BOOKING-$bookingId',
                  version: QrVersions.auto,
                  size: 160.0,
                  eyeStyle: QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: colorScheme.primary,
                  ),
                  dataModuleStyle: QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${l10n.bookingIdLabel}: $bookingId',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteInfo(String label, String city) {
    return Column(
      crossAxisAlignment: label == 'ORIGIN' ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(city, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildDetail(String label, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color ?? Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildTicketCutter() {
    return Row(
      children: [
        const SizedBox(
          height: 20,
          width: 10,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xFF2196F3), // Match primary color
              borderRadius: BorderRadius.only(topRight: Radius.circular(10), bottomRight: Radius.circular(10)),
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Flex(
                direction: Axis.horizontal,
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  (constraints.constrainWidth() / 10).floor(),
                  (index) => const SizedBox(
                    width: 5,
                    height: 1,
                    child: DecoratedBox(decoration: BoxDecoration(color: Colors.grey)),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(
          height: 20,
          width: 10,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xFF2196F3), // Match primary color
              borderRadius: BorderRadius.only(topLeft: Radius.circular(10), bottomLeft: Radius.circular(10)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSafetyInstructions(BuildContext context, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_rounded, color: Colors.white, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.safetyInstructionText,
              style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
