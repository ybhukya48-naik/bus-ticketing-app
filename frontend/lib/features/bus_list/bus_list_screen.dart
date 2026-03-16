import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/bus_api_service.dart';
import '../../core/services/app_session.dart';
import '../../core/widgets/app_notification.dart';
import '../../providers/bus_search_provider.dart';

class BusListScreen extends StatefulWidget {
  const BusListScreen({super.key});

  @override
  State<BusListScreen> createState() => _BusListScreenState();
}

class _BusListScreenState extends State<BusListScreen> {
  final _busApi = BusApiService();
  final Set<String> _expanded = {};
  final Set<String> _compare = {};
  final Map<String, List<Map<String, dynamic>>> _timelineBySchedule = {};
  final Set<String> _timelineLoading = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BusSearchProvider>().searchBuses(
            source: AppSession.source,
            destination: AppSession.destination,
            journeyDate: AppSession.journeyDate,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final searchProvider = context.watch<BusSearchProvider>();
    final availableTypes = searchProvider.results
        .map((raw) => (Map<String, dynamic>.from(raw as Map)['bus_type'] ?? '')
            .toString()
            .trim())
        .where((type) => type.isNotEmpty)
        .toSet()
        .toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    final compareBuses = searchProvider.results
        .where((raw) => _compare.contains(
            Map<String, dynamic>.from(raw as Map)['schedule_id']?.toString() ??
                ''))
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Buses')),
      body: searchProvider.loading
          ? _loadingSkeleton()
          : searchProvider.error != null
              ? Center(child: Text(searchProvider.error!))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                  children: [
                    Card(
                      child: ListTile(
                        title: Text(
                            '${AppSession.source} -> ${AppSession.destination}'),
                        subtitle: Text(AppSession.journeyDate),
                        trailing: TextButton(
                          onPressed: () => context.go('/home'),
                          child: const Text('Modify'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    if (availableTypes.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: availableTypes
                            .map((type) => Chip(label: Text(type)))
                            .toList(),
                      ),
                    const SizedBox(height: 12),
                    if (searchProvider.results.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'No buses available for this route yet',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                  'Choose one of the available routes below to see live bus options.'),
                              if (searchProvider.suggestions.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: searchProvider.suggestions
                                      .take(8)
                                      .map((route) {
                                    final source = route['source'] ?? '';
                                    final destination =
                                        route['destination'] ?? '';
                                    return ActionChip(
                                      label: Text('$source -> $destination'),
                                      onPressed: () {
                                        AppSession.source = source;
                                        AppSession.destination = destination;
                                        context
                                            .read<BusSearchProvider>()
                                            .searchBuses(
                                              source: source,
                                              destination: destination,
                                              journeyDate:
                                                  AppSession.journeyDate,
                                            );
                                      },
                                    );
                                  }).toList(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ...searchProvider.results.map((rawBus) {
                      final bus = Map<String, dynamic>.from(rawBus as Map);
                      final fare = bus['base_fare']?.toString() ?? '-';
                      final scheduleId = bus['schedule_id']?.toString() ?? '';
                      final expanded = _expanded.contains(scheduleId);
                      final comparing = _compare.contains(scheduleId);
                      final distance = _distanceKmLabel(bus['distance_km']);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.primaryNavy.withAlpha(245),
                              AppColors.primaryNavy.withAlpha(225),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryNavy.withAlpha(40),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              _setSelectedTripMeta(bus);
                              context.push('/bus-details');
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              (bus['operator_name'] ??
                                                      'Operator')
                                                  .toString(),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                              ),
                                              maxLines: 1,
                                              overflow:
                                                  TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              bus['bus_type'] ?? 'Bus',
                                              style: TextStyle(
                                                color:
                                                    Colors.white.withAlpha(180),
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: AppColors.accentGold,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              'INR $fare',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            Text(
                                              '${bus['seats_available'] ?? 0} left',
                                              style: TextStyle(
                                                color: Colors.white
                                                    .withAlpha(180),
                                                fontSize: 10,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _timeOnly(bus['departure_time']
                                                ?.toString()),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            'Depart',
                                            style: TextStyle(
                                              color: Colors.white
                                                  .withAlpha(160),
                                              fontSize: 10,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        children: [
                                          Text(
                                            distance,
                                            style: TextStyle(
                                              color: Colors.white
                                                  .withAlpha(160),
                                              fontSize: 11,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Container(
                                            height: 1.5,
                                            width: 40,
                                            color: Colors.white
                                                .withAlpha(100),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Direct',
                                            style: TextStyle(
                                              color: Colors.white
                                                  .withAlpha(160),
                                              fontSize: 10,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            _timeOnly(bus['arrival_time']
                                                ?.toString()),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            'Arrive',
                                            style: TextStyle(
                                              color: Colors.white
                                                  .withAlpha(160),
                                              fontSize: 10,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Wrap(
                                        spacing: 4,
                                        children: [
                                          Icon(Icons.star,
                                              color: AppColors.accentGold,
                                              size: 14),
                                          Text(
                                            '${bus['rating'] ?? 4.0}',
                                            style: TextStyle(
                                              color: Colors.white
                                                  .withAlpha(180),
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Wrap(
                                        spacing: 4,
                                        children: const [
                                          Icon(Icons.wifi,
                                              size: 12,
                                              color: Colors.white70),
                                          Icon(Icons.charging_station,
                                              size: 12,
                                              color: Colors.white70),
                                          Icon(Icons.movie_filter_outlined,
                                              size: 12,
                                              color: Colors.white70),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          SizedBox(
                                            width: 28,
                                            height: 28,
                                            child: IconButton(
                                              padding: EdgeInsets.zero,
                                              icon: const Icon(
                                                  Icons.photo_camera_outlined),
                                              iconSize: 14,
                                              color: Colors.white70,
                                              onPressed: () =>
                                                  _openGallery(bus),
                                            ),
                                          ),
                                          SizedBox(
                                            width: 28,
                                            height: 28,
                                            child: IconButton(
                                              padding: EdgeInsets.zero,
                                              icon: Icon(expanded
                                                  ? Icons.keyboard_arrow_up
                                                  : Icons.keyboard_arrow_down),
                                              iconSize: 14,
                                              color: Colors.white70,
                                              onPressed: () =>
                                                  _toggleTimeline(scheduleId),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Checkbox(
                                        value: comparing,
                                        onChanged: (value) => _toggleCompare(scheduleId, value == true),
                                        side: const BorderSide(color: Colors.white70),
                                        checkColor: AppColors.primaryNavy,
                                        fillColor: WidgetStateProperty.resolveWith((states) {
                                          if (states.contains(WidgetState.selected)) {
                                            return AppColors.accentGold;
                                          }
                                          return Colors.transparent;
                                        }),
                                      ),
                                      const Text('Compare', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
      bottomNavigationBar: _compare.isEmpty
          ? null
          : SafeArea(
              top: false,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
                ),
                child: Row(
                  children: [
                    Expanded(
                        child: Text('${_compare.length} selected for compare')),
                    ElevatedButton(
                      onPressed: compareBuses.length < 2
                          ? null
                          : () => _openCompare(compareBuses),
                      child: const Text('Compare'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  void _setSelectedTripMeta(Map<String, dynamic> bus) {
    AppSession.selectedScheduleId = bus['schedule_id']?.toString();
    AppSession.selectedBusType = bus['bus_type']?.toString();
    AppSession.selectedBusNumber = bus['bus_number']?.toString();
    AppSession.selectedOperatorName = bus['operator_name']?.toString();
    AppSession.selectedDepartureTime = bus['departure_time']?.toString();
    AppSession.selectedArrivalTime = bus['arrival_time']?.toString();
  }

  void _toggleCompare(String scheduleId, bool selected) {
    setState(() {
      if (selected) {
        if (_compare.length >= 3) {
          AppNotification.show(context, message: 'You can compare up to 3 buses at a time', type: NotificationType.warning);
          return;
        }
        _compare.add(scheduleId);
      } else {
        _compare.remove(scheduleId);
      }
    });
  }

  Future<void> _toggleTimeline(String scheduleId) async {
    if (_expanded.contains(scheduleId)) {
      setState(() => _expanded.remove(scheduleId));
      return;
    }

    setState(() => _expanded.add(scheduleId));
    if (_timelineBySchedule.containsKey(scheduleId)) {
      return;
    }

    setState(() => _timelineLoading.add(scheduleId));
    try {
      final data = await _busApi.boardingPoints(scheduleId);
      final boarding = List<Map<String, dynamic>>.from(
          (data['boarding'] ?? const [])
              .map((e) => Map<String, dynamic>.from(e as Map)));
      final dropping = List<Map<String, dynamic>>.from(
          (data['dropping'] ?? const [])
              .map((e) => Map<String, dynamic>.from(e as Map)));
      final timeline = [...boarding, ...dropping]..sort((a, b) =>
          (a['stop_time']?.toString() ?? '')
              .compareTo(b['stop_time']?.toString() ?? ''));
      if (!mounted) {
        return;
      }
      setState(() {
        _timelineBySchedule[scheduleId] = timeline;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _timelineBySchedule[scheduleId] = const [];
      });
    } finally {
      if (mounted) {
        setState(() => _timelineLoading.remove(scheduleId));
      }
    }
  }

  Widget _buildTimeline(List<Map<String, dynamic>> timeline,
      {required bool loading}) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: LinearProgressIndicator(),
      );
    }
    if (timeline.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text('No intermediate stop data available for this trip yet.'),
      );
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: const Color(0xFFF7F8FB),
      ),
      child: Column(
        children: timeline.map((stop) {
          final stopName = stop['stop_name']?.toString() ?? 'Stop';
          final time = _timeOnly(stop['stop_time']?.toString());
          return Row(
            children: [
              const Icon(Icons.circle, size: 8, color: AppColors.primaryRed),
              const SizedBox(width: 8),
              Expanded(child: Text(stopName)),
              Text(time),
            ],
          );
        }).toList(),
      ),
    );
  }

  void _openGallery(Map<String, dynamic> bus) {
    final busType = bus['bus_type']?.toString() ?? 'Bus';
    final images = [
      'https://picsum.photos/seed/${bus['schedule_id'] ?? 'a'}/700/420',
      'https://picsum.photos/seed/${bus['bus_number'] ?? 'b'}/700/420',
      'https://picsum.photos/seed/${busType.hashCode}/700/420',
    ];

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        return SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.6,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text('$busType interior photos',
                    style: Theme.of(ctx)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ),
              Expanded(
                child: PageView.builder(
                  itemCount: images.length,
                  itemBuilder: (_, index) => Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(images[index], fit: BoxFit.cover),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openCompare(List<Map<String, dynamic>> buses) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        return SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.65,
          child: ListView(
            padding: const EdgeInsets.all(10),
            children: [
              Text('Compare Buses',
                  style: Theme.of(ctx)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 7),
              DataTable(
                columns: buses
                    .map((b) => DataColumn(
                        label: Text(
                            (b['operator_name'] ?? 'Operator').toString())))
                    .toList(),
                rows: [
                  DataRow(
                      cells: buses
                          .map((b) =>
                              DataCell(Text('INR ${b['base_fare'] ?? '-'}')))
                          .toList()),
                  DataRow(
                      cells: buses
                          .map((b) =>
                              DataCell(Text((b['bus_type'] ?? '-').toString())))
                          .toList()),
                  DataRow(
                      cells: buses
                          .map((b) => DataCell(
                              Text('${b['seats_available'] ?? 0} seats')))
                          .toList()),
                  DataRow(
                      cells: buses
                          .map((b) =>
                              DataCell(Text('${b['rating'] ?? 4.0} rating')))
                          .toList()),
                ],
              ),
              const SizedBox(height: 6),
              const Text('Rows: Fare, Bus Type, Seats Left, Rating'),
            ],
          ),
        );
      },
    );
  }

  String _timeOnly(String? isoTime) {
    if (isoTime == null || isoTime.length < 16) {
      return '--:--';
    }
    return isoTime.substring(11, 16);
  }

  String _distanceKmLabel(dynamic value) {
    final parsed = double.tryParse(value?.toString() ?? '');
    if (parsed == null || parsed <= 0) {
      return '0 km';
    }
    if (parsed == parsed.roundToDouble()) {
      return '${parsed.toInt()} km';
    }
    return '${parsed.toStringAsFixed(1)} km';
  }

  Widget _loadingSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      itemCount: 5,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          height: 110,
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}
