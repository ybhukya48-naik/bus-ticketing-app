import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/app_session.dart';
import '../../core/services/bus_api_service.dart';
import '../../core/services/booking_api_service.dart';
import '../../core/widgets/auth_gate.dart';

class SeatSelectionScreen extends StatefulWidget {
  const SeatSelectionScreen({super.key});

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  final _busApi = BusApiService();
  final _bookingApi = BookingApiService();
  final Set<String> selected = {};
  List<Map<String, dynamic>> seats = const [];
  bool loading = true;
  bool locking = false;
  String activeDeck = 'lower';
  bool showBoardingPreview = true;

  @override
  void initState() {
    super.initState();
    _loadSeats();
  }

  @override
  Widget build(BuildContext context) {
    final total =
        selected.fold<double>(0, (sum, seatNo) => sum + _seatPrice(seatNo));
    final lower =
        seats.where((s) => (s['deck'] ?? 'lower') == 'lower').toList();
    final upper =
        seats.where((s) => (s['deck'] ?? 'lower') == 'upper').toList();
    final hasUpper = upper.isNotEmpty;
    final visibleSeats = activeDeck == 'upper' ? upper : lower;

    return Scaffold(
      appBar: AppBar(title: const Text('Seat Selection')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (showBoardingPreview)
                  _BoardingPreview(
                    source: AppSession.source,
                    onClose: () => setState(() => showBoardingPreview = false),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child:
                      _SunlightIndicator(departureDate: AppSession.journeyDate),
                ),
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _Legend(color: Color(0xFF6FCF97), text: 'Available'),
                      _Legend(color: Color(0xFFD9D9D9), text: 'Booked'),
                      _Legend(
                          color: Color(0xFFFFF8E1), text: 'Female Reserved'),
                      _Legend(
                          color: AppColors.accentGold,
                          text: 'Selected',
                          textColor: Colors.white),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Icon(Icons.window_outlined, size: 16),
                      SizedBox(width: 4),
                      Text('Window side seats are marked'),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Lower Deck'),
                        selected: activeDeck == 'lower',
                        onSelected: (_) => setState(() => activeDeck = 'lower'),
                      ),
                      const SizedBox(width: 8),
                      if (hasUpper)
                        ChoiceChip(
                          label: const Text('Upper Deck'),
                          selected: activeDeck == 'upper',
                          onSelected: (_) =>
                              setState(() => activeDeck = 'upper'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        activeDeck == 'upper' ? 'Upper Deck' : 'Lower Deck',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      _SeatGrid(
                          items: visibleSeats,
                          selected: selected,
                          onTap: _onSeatTap),
                    ],
                  ),
                ),
              ],
            ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(14),
        decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)]),
        child: Row(
          children: [
            Expanded(
                child: Text(
                    'Seats: ${selected.join(', ')}\nTotal: INR ${total.toStringAsFixed(0)}')),
            ElevatedButton(
              onPressed: selected.isEmpty || locking
                  ? null
                  : () async {
                      final ok = await ensureLoggedIn(context,
                          actionLabel: 'seat booking');
                      if (!context.mounted) {
                        return;
                      }
                      if (!ok) {
                        return;
                      }

                      final token = AppSession.userToken;
                      final scheduleId = AppSession.selectedScheduleId;
                      if (token == null || scheduleId == null) {
                        return;
                      }

                      setState(() => locking = true);
                      try {
                        await _bookingApi.lockSeats(
                            token: token,
                            scheduleId: scheduleId,
                            seats: selected.toList());
                        AppSession.selectedSeats = selected.toList();
                        AppSession.totalFare = total;
                        if (!context.mounted) {
                          return;
                        }
                        context.push('/boarding-selection');
                      } catch (_) {
                        if (!context.mounted) {
                          return;
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'Seat lock failed. Please reselect seats.')),
                        );
                      } finally {
                        if (mounted) {
                          setState(() => locking = false);
                        }
                      }
                    },
              child: Text(locking ? 'Locking seats...' : 'Continue'),
            ),
          ],
        ),
      ),
    );
  }

  double _seatPrice(String seatNo) {
    final match = seats.where((s) => s['seat_number']?.toString() == seatNo);
    if (match.isEmpty) {
      return 0;
    }
    final fare = match.first['fare'];
    if (fare is num) {
      return fare.toDouble();
    }
    return double.tryParse(fare?.toString() ?? '') ?? 0;
  }

  void _onSeatTap(Map<String, dynamic> seat) async {
    final seatNo = seat['seat_number']?.toString() ?? '';
    if (seatNo.isEmpty) {
      return;
    }
    final isBooked = seat['is_booked'] == true;
    if (isBooked) {
      return;
    }

    final tip = _seatTip(seat);
    final fare = seat['fare']?.toString() ?? '0';

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        final chosen = selected.contains(seatNo);
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Seat $seatNo',
                  style: Theme.of(ctx)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text('INR $fare • ${seat['type'] ?? 'seat'}'),
              const SizedBox(height: 6),
              Text(tip),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    setState(() {
                      if (selected.contains(seatNo)) {
                        selected.remove(seatNo);
                      } else {
                        selected.add(seatNo);
                      }
                    });
                  },
                  child: Text(chosen ? 'Remove Seat' : 'Select Seat'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _seatTip(Map<String, dynamic> seat) {
    final seatNo = seat['seat_number']?.toString() ?? 'Seat';
    final type = seat['type']?.toString() ?? '';
    if (type.toLowerCase().contains('sleeper')) {
      return '$seatNo: Charging port near the headboard and a shared AC vent.';
    }
    return '$seatNo: Charging port below the seat and adjustable reading light.';
  }

  Future<void> _loadSeats() async {
    final scheduleId = AppSession.selectedScheduleId;
    if (scheduleId == null) {
      setState(() => loading = false);
      return;
    }

    try {
      final data = await _busApi.seats(scheduleId);
      setState(() {
        seats = _normalizeSeats(data);
      });
    } finally {
      setState(() => loading = false);
    }
  }

  List<Map<String, dynamic>> _normalizeSeats(Map<String, dynamic> payload) {
    final decks = payload['decks'];
    if (decks is Map) {
      final normalized = <Map<String, dynamic>>[];
      for (final entry in decks.entries) {
        final deck = entry.key.toString();
        final list = entry.value;
        if (list is! List) {
          continue;
        }
        for (final item in list) {
          final seat = Map<String, dynamic>.from(item as Map);
          final status = seat['status']?.toString() ?? 'available';
          normalized.add({
            'seat_number': seat['seat_id']?.toString() ?? '',
            'deck': deck,
            'row_no': seat['row'],
            'column_no': seat['column'],
            'fare': seat['price'] ?? 0,
            'is_booked': status == 'booked' || status == 'blocked',
            'status': status,
          });
        }
      }
      return normalized;
    }

    final legacySeats = payload['seats'];
    if (legacySeats is List) {
      return legacySeats
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }
    return const [];
  }
}

class _SeatGrid extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final Set<String> selected;
  final ValueChanged<Map<String, dynamic>> onTap;

  const _SeatGrid(
      {required this.items, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final maxColumn = items.fold<int>(4, (prev, item) {
      final col = int.tryParse(item['column_no']?.toString() ?? '') ?? 4;
      return col > prev ? col : prev;
    });

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE1EA)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('Left', style: TextStyle(color: Colors.black54)),
              Row(
                children: [
                  Icon(Icons.directions_bus_filled_outlined, size: 18),
                  SizedBox(width: 4),
                  Text('Driver', style: TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
              Text('Right', style: TextStyle(color: Colors.black54)),
            ],
          ),
          const SizedBox(height: 10),
          GridView.builder(
            itemCount: items.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: maxColumn,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10),
            itemBuilder: (_, index) {
              final seat = items[index];
              final seatNo = seat['seat_number']?.toString() ?? 'S${index + 1}';
              final isBooked = seat['is_booked'] == true;
              final status = seat['status']?.toString() ?? 'available';
              final isSelected = selected.contains(seatNo);
              final fare = seat['fare']?.toString() ?? '999';
              final isFemaleReserved = status == 'female_reserved';
              final col =
                  int.tryParse(seat['column_no']?.toString() ?? '') ?? 1;
              final isWindow = col == 1 || col == maxColumn;

              Color color;
              if (isBooked) {
                color = const Color(0xFFD9D9D9);
              } else if (isFemaleReserved) {
                color = const Color(0xFFFFF8E1);
              } else if (isSelected) {
                color = AppColors.accentGold;
              } else {
                color = const Color(0xFF6FCF97);
              }

              return InkWell(
                onTap: isBooked ? null : () => onTap(seat),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.black12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.event_seat,
                              size: 16,
                              color:
                                  isSelected ? Colors.white : Colors.black87),
                          if (isWindow) ...[
                            const SizedBox(width: 2),
                            Icon(Icons.window_outlined,
                                size: 12,
                                color:
                                    isSelected ? Colors.white : Colors.black54),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        seatNo,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 10,
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'INR $fare',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 9,
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String text;
  final Color textColor;

  const _Legend(
      {required this.color, required this.text, this.textColor = Colors.black});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(color: textColor)),
      ],
    );
  }
}

class _SunlightIndicator extends StatelessWidget {
  final String departureDate;

  const _SunlightIndicator({required this.departureDate});

  @override
  Widget build(BuildContext context) {
    final nowHour = DateTime.now().hour;
    final sunnySide = nowHour < 12 ? 'right' : 'left';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDE7),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.wb_sunny_outlined, size: 18),
          const SizedBox(width: 8),
          Expanded(
              child: Text(
                  'Sunlight likely on $sunnySide side during this journey ($departureDate).')),
        ],
      ),
    );
  }
}

class _BoardingPreview extends StatelessWidget {
  final String source;
  final VoidCallback onClose;

  const _BoardingPreview({required this.source, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.map_outlined),
            const SizedBox(width: 8),
            Expanded(
                child: Text('Boarding preview: $source main boarding zone')),
            IconButton(
                onPressed: onClose, icon: const Icon(Icons.keyboard_arrow_up)),
          ],
        ),
      ),
    );
  }
}
