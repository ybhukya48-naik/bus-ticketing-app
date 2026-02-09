import 'package:flutter/material.dart';
import 'dart:async';
import 'package:bus_ticketing_app/models/bus.dart';
import 'package:bus_ticketing_app/passenger_details_screen.dart';
import 'package:bus_ticketing_app/services/booking_creation_service.dart';
import 'package:bus_ticketing_app/services/auth_service.dart';
import 'package:bus_ticketing_app/l10n/app_localizations.dart';

class SeatSelectionScreen extends StatefulWidget {
  final Bus bus;
  final String date;

  const SeatSelectionScreen({super.key, required this.bus, required this.date});

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  final List<int> _selectedSeats = [];
  List<int> _bookedSeats = []; 
  
  final BookingCreationService _bookingService = BookingCreationService();
  final AuthService _authService = AuthService();
  
  Timer? _countdownTimer;
  Timer? _seatSyncTimer;
  int _remainingSeconds = 600; 

  @override
  void initState() {
    super.initState();
    _startTimer();
    _startSeatSync();
    _fetchInitialSeats();
  }

  Future<void> _fetchInitialSeats() async {
    String travelDate = widget.date;
    if (travelDate.length > 10) {
      travelDate = travelDate.substring(0, 10);
    }
    final lockedSeats = await _bookingService.getLockedSeats(widget.bus.id, travelDate);
    if (mounted) {
      setState(() {
        _bookedSeats = lockedSeats;
      });
    }
  }

  @override
  void dispose() {
    _unlockAllSelectedSeats();
    _countdownTimer?.cancel();
    _seatSyncTimer?.cancel();
    super.dispose();
  }

  Future<void> _unlockAllSelectedSeats() async {
    if (_selectedSeats.isNotEmpty) {
      final token = await _authService.getToken();
      if (token != null) {
        await _bookingService.unlockSeats(widget.bus.id, _selectedSeats, token);
      }
    }
  }

  void _startSeatSync() {
    _seatSyncTimer = Timer.periodic(const Duration(seconds: 15), (timer) async {
      if (mounted) {
        String travelDate = widget.date;
        if (travelDate.length > 10) {
          travelDate = travelDate.substring(0, 10);
        }
        final lockedSeats = await _bookingService.getLockedSeats(widget.bus.id, travelDate);
        if (mounted) {
          setState(() {
            _bookedSeats = lockedSeats;
          });
        }
      }
    });
  }

  void _startTimer() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _countdownTimer?.cancel();
        _showTimeoutDialog();
      }
    });
  }

  void _showTimeoutDialog() {
    _unlockAllSelectedSeats();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(AppLocalizations.of(context)!.sessionExpired, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(AppLocalizations.of(context)!.sessionExpiredMessage),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
            child: Text(AppLocalizations.of(context)!.restart),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  double _calculateTotal() {
    double basePrice = double.tryParse(widget.bus.price) ?? 0.0;
    double total = 0;
    for (int seat in _selectedSeats) {
      // Premium for sleeper seats (even numbers in this mock)
      total += (seat % 2 == 0) ? basePrice * 1.2 : basePrice;
    }
    
    // Group Discount: 10% off for 3 or more seats
    if (_selectedSeats.length >= 3) {
      total = total * 0.9;
    }
    
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.bus.busNumber, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(
              AppLocalizations.of(context)!.journeySummary(widget.bus.route, widget.date),
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.location_on_outlined, color: Colors.blue),
            onPressed: () {
              // Open tracking screen
              Navigator.pushNamed(context, '/tracker', arguments: widget.bus.busNumber);
            },
            tooltip: AppLocalizations.of(context)!.trackBus,
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.timer_outlined, color: Colors.red, size: 16),
                const SizedBox(width: 4),
                Text(
                  _formatTime(_remainingSeconds),
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchInitialSeats,
            tooltip: AppLocalizations.of(context)!.refreshSeats,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade200, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.selectSeats,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const Divider(height: 24),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 5,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1,
                      ),
                      itemCount: widget.bus.capacity,
                      itemBuilder: (context, index) {
                        int seatNumber = index + 1;
                        return _buildSeatItem(seatNumber, colorScheme);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildBottomSummary(colorScheme),
        ],
      ),
    );
  }

  Widget _buildSeatItem(int seatNumber, ColorScheme colorScheme) {
    bool isBooked = _bookedSeats.contains(seatNumber);
    bool isSelected = _selectedSeats.contains(seatNumber);

    Color seatColor = Colors.grey.shade100;
    Color borderColor = Colors.grey.shade300;
    Color textColor = Colors.black54;

    if (isBooked) {
      seatColor = Colors.grey.shade300;
      borderColor = Colors.grey.shade400;
      textColor = Colors.grey.shade600;
    } else if (isSelected) {
      seatColor = colorScheme.primary.withValues(alpha: 0.1);
      borderColor = colorScheme.primary;
      textColor = colorScheme.primary;
    }

    return GestureDetector(
      onTap: isBooked ? null : () async {
        final token = await _authService.getToken();
        if (token == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(AppLocalizations.of(context)!.pleaseLoginToBook)),
            );
          }
          return;
        }

        if (isSelected) {
          final success = await _bookingService.unlockSeats(widget.bus.id, [seatNumber], token);
          if (success && mounted) {
            setState(() {
              _selectedSeats.remove(seatNumber);
            });
          }
        } else {
          if (_selectedSeats.length < 6) {
            String travelDate = widget.date;
            if (travelDate.length > 10) {
              travelDate = travelDate.substring(0, 10);
            }
            final success = await _bookingService.lockSeats(widget.bus.id, [seatNumber], token, travelDate);
            if (success && mounted) {
              setState(() {
                _selectedSeats.add(seatNumber);
              });
            } else if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context)!.seatAlreadyLocked),
                action: SnackBarAction(
                  label: AppLocalizations.of(context)!.refresh,
                  onPressed: _fetchInitialSeats,
                ),
              ),
            );
          }
          } else {
            if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(AppLocalizations.of(context)!.maxSeatsReached)),
            );
          }
          }
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: seatColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor, width: isSelected ? 2 : 1.5),
        ),
        child: Center(
          child: Text(
            seatNumber.toString(),
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected || isBooked ? FontWeight.bold : FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSummary(ColorScheme colorScheme) {
    if (_selectedSeats.isEmpty) return const SizedBox();

    return Container(
      padding: EdgeInsets.fromLTRB(24, 12, 24, MediaQuery.of(context).padding.bottom + 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, -5))
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_selectedSeats.length >= 3)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.stars_rounded, color: Colors.green, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.groupDiscountApplied,
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ],
              ),
            )
          else if (_selectedSeats.length == 2)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: colorScheme.primary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.addMoreForDiscount,
                      style: const TextStyle(color: Color(0xFF6200EE), fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.seatsLabel(_selectedSeats.join(", ")),
                      style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${_calculateTotal().toStringAsFixed(0)}',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: colorScheme.primary),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PassengerDetailsScreen(
                        bus: widget.bus,
                        date: widget.date,
                        selectedSeats: _selectedSeats,
                        totalFare: _calculateTotal(),
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 8,
                  shadowColor: colorScheme.primary.withValues(alpha: 0.4),
                ),
                child: Row(
                  children: [
                    Text(
                      AppLocalizations.of(context)!.continue_btn,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
