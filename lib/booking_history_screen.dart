import 'package:flutter/material.dart';
import 'package:bus_ticketing_app/l10n/app_localizations.dart';
import 'package:shimmer/shimmer.dart';
import 'package:bus_ticketing_app/models/booking.dart';
import 'package:bus_ticketing_app/services/booking_service.dart';
import 'package:bus_ticketing_app/services/bus_service.dart';
import 'package:bus_ticketing_app/live_tracking_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qr_flutter/qr_flutter.dart';

class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen({super.key});

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  late Future<List<Booking>> futureBookings = Future.value([]);
  String? _token;

  @override
  void initState() {
    super.initState();
    _loadTokenAndFetchBookings();
  }

  Future<void> _loadTokenAndFetchBookings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('jwt_token');
    debugPrint('!!! Loading Booking History for token: ${_token != null ? "FOUND" : "NOT FOUND"} !!!');

    if (_token != null) {
      // Show a message if it takes too long (server waking up)
      Future.delayed(const Duration(seconds: 10), () {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.serverWakingUp),
          duration: const Duration(seconds: 15),
        ),
      );
        }
      });

      setState(() {
        futureBookings = BookingService().fetchBookingHistory(_token!);
      });
    } else {
      debugPrint('!!! No token found in SharedPreferences !!!');
      setState(() {
        futureBookings = Future.error(AppLocalizations.of(context)!.userNotLoggedIn);
      });
    }
  }

  void _viewFullTicket(Booking booking) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              AppLocalizations.of(context)!.eTicketWallet,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)!.availableOffline,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: QrImageView(
                data: 'TICKET-${booking.bookingId}-${booking.busNumber}',
                version: QrVersions.auto,
                size: 250.0,
                gapless: false,
              ),
            ),
            const SizedBox(height: 40),
            _buildDetailRow(AppLocalizations.of(context)!.busNumber, booking.busNumber),
            _buildDetailRow(AppLocalizations.of(context)!.route, booking.route),
            _buildDetailRow(AppLocalizations.of(context)!.seats, booking.numberOfSeats.toString()),
            _buildDetailRow(AppLocalizations.of(context)!.status, booking.status),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () => _downloadTicket(booking),
                icon: const Icon(Icons.file_download_outlined),
                label: Text(AppLocalizations.of(context)!.downloadPdf),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _downloadTicket(Booking booking) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.downloadingTicket(booking.busNumber))),
    );
    // Simulation of PDF generation
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.ticketSaved)),
      );
    });
  }

  void _cancelBooking(Booking booking) {
    if (_token == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.cancelTicket),
        content: Text(AppLocalizations.of(context)!.cancelConfirmation),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context)!.no)),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              final l10n = AppLocalizations.of(context)!;

              navigator.pop(); // Close dialog
              
              // Show loading
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(child: CircularProgressIndicator()),
              );

              final success = await BookingService().cancelBooking(int.parse(booking.id), _token!);
              
              if (!mounted) return;
              navigator.pop(); // Remove loading

              if (success) {
                scaffoldMessenger.showSnackBar(
                  SnackBar(content: Text(l10n.cancellationSubmitted)),
                );
                _loadTokenAndFetchBookings(); // Refresh list
              } else {
                scaffoldMessenger.showSnackBar(
                  SnackBar(content: Text(l10n.errorCancelling)),
                );
              }
            },
            child: Text(AppLocalizations.of(context)!.yesCancel, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _trackBus(Booking booking) async {
    if (booking.busId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.trackingNotAvailable)),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final bus = await BusService().fetchBusById(int.parse(booking.busId!));
      if (!mounted) return;
      Navigator.of(context).pop(); // Remove loading

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => LiveTrackingScreen(bus: bus),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // Remove loading
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.errorLoadingTracking(e.toString()))),
      );
    }
  }

  void _rebook(Booking booking) {
    // Navigate to home and potentially pre-fill the search (simulation)
    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.rebooking(booking.route)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showRatingDialog(Booking booking) {
    double rating = 0;
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(l10n.rateJourney, style: const TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.tripFeedback(booking.busNumber), textAlign: TextAlign.center),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    icon: Icon(
                      index < rating ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: Colors.amber,
                      size: 40,
                    ),
                    onPressed: () => setState(() => rating = index + 1.0),
                  );
                }),
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  hintText: l10n.shareFeedback,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel_btn.toUpperCase()),
            ),
            ElevatedButton(
              onPressed: rating == 0 ? null : () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.thankYouFeedback)),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6200EE),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(l10n.submit.toUpperCase()),
            ),
          ],
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.myBookings,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1D1B20)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1D1B20)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<List<Booking>>(
        future: futureBookings,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildShimmerLoading();
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.error_outline_rounded, size: 48, color: Colors.redAccent),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${snapshot.error}',
                    style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _loadTokenAndFetchBookings,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6200EE),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(AppLocalizations.of(context)!.retry.toUpperCase()),
                  ),
                ],
              ),
            );
          } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                Booking booking = snapshot.data![index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6200EE).withValues(alpha: 0.06),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Ticket Header
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6200EE), Color(0xFF3700B3)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(24),
                            topRight: Radius.circular(24),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              booking.busNumber,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                AppLocalizations.of(context)!.confirmed,
                                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Ticket Body
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF6200EE).withValues(alpha: 0.05),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.route_rounded, color: Color(0xFF6200EE), size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    booking.route,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1D1B20)),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8F9FE),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildBookingInfo(AppLocalizations.of(context)!.date.toUpperCase(), booking.bookingDate),
                                  _buildBookingInfo(AppLocalizations.of(context)!.seats.toUpperCase(), '${booking.numberOfSeats}'),
                                  _buildBookingInfo(AppLocalizations.of(context)!.price.toUpperCase(), '₹${booking.totalPrice.toStringAsFixed(0)}'),
                                ],
                              ),
                            ),
                            if (booking.qrCodeData != null && booking.qrCodeData!.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              GestureDetector(
                                onTap: () => _showQrDialog(booking),
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: Colors.grey.shade200),
                                      ),
                                      child: QrImageView(
                                        data: booking.qrCodeData!,
                                        version: QrVersions.auto,
                                        size: 100.0,
                                        eyeStyle: const QrEyeStyle(
                                          eyeShape: QrEyeShape.square,
                                          color: Color(0xFF1D1B20),
                                        ),
                                        dataModuleStyle: const QrDataModuleStyle(
                                          dataModuleShape: QrDataModuleShape.square,
                                          color: Color(0xFF1D1B20),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      AppLocalizations.of(context)!.tapToEnlarge,
                                      style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      // Ticket Actions
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FE),
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(24),
                            bottomRight: Radius.circular(24),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextButton.icon(
                                    onPressed: () => _trackBus(booking),
                                    icon: const Icon(Icons.location_on_rounded, size: 18),
                                    label: Text(AppLocalizations.of(context)!.track, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                    style: TextButton.styleFrom(foregroundColor: const Color(0xFF6200EE)),
                                  ),
                                ),
                                Container(width: 1, height: 20, color: Colors.grey[300]),
                                Expanded(
                                  child: TextButton.icon(
                                    onPressed: () => _viewFullTicket(booking),
                                    icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                                    label: Text(AppLocalizations.of(context)!.wallet_btn, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                    style: TextButton.styleFrom(foregroundColor: const Color(0xFF6200EE)),
                                  ),
                                ),
                                Container(width: 1, height: 20, color: Colors.grey[300]),
                                Expanded(
                                  child: TextButton.icon(
                                    onPressed: () => _cancelBooking(booking),
                                    icon: const Icon(Icons.cancel_outlined, size: 18),
                                    label: Text(AppLocalizations.of(context)!.cancel_btn, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                    style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 1),
                            Row(
                              children: [
                                Expanded(
                                  child: TextButton.icon(
                                    onPressed: () => _rebook(booking),
                                    icon: const Icon(Icons.refresh_rounded, size: 18),
                                    label: Text(AppLocalizations.of(context)!.rebook, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                    style: TextButton.styleFrom(foregroundColor: Colors.teal),
                                  ),
                                ),
                                Container(width: 1, height: 20, color: Colors.grey[300]),
                                Expanded(
                                  child: TextButton.icon(
                                    onPressed: () => _showRatingDialog(booking),
                                    icon: const Icon(Icons.star_rounded, size: 18),
                                    label: Text(AppLocalizations.of(context)!.rateTrip, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                    style: TextButton.styleFrom(foregroundColor: Colors.orange),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          } else {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6200EE).withValues(alpha: 0.05),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.history_rounded, size: 64, color: const Color(0xFF6200EE).withValues(alpha: 0.2)),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    AppLocalizations.of(context)!.noBookings,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1D1B20)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context)!.startJourneyToday,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildBookingInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1D1B20)),
        ),
      ],
    );
  }

  Widget _buildShimmerLoading() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            margin: const EdgeInsets.only(bottom: 20),
            height: 250,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        );
      },
    );
  }

  void _showQrDialog(Booking booking) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLocalizations.of(context)!.boardingPass,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1D1B20)),
              ),
              const SizedBox(height: 8),
              Text(
                booking.busNumber,
                style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: QrImageView(
                  data: booking.qrCodeData!,
                  version: QrVersions.auto,
                  size: 200.0,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Color(0xFF1D1B20),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6200EE),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: Text(AppLocalizations.of(context)!.close, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}