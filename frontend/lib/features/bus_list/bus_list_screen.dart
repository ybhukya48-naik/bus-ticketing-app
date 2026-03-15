import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/bus_api_service.dart';
import '../../core/services/app_session.dart';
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
                  padding: const EdgeInsets.all(16),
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
                    const SizedBox(height: 10),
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
                                    ?.copyWith(fontWeight: FontWeight.w800),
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
                      final timeline =
                          _timelineBySchedule[scheduleId] ?? const [];
                      final comparing = _compare.contains(scheduleId);
                      final distance = bus['distance_km']?.toString() ?? '-';
                      final serviceType = (bus['service_type'] ?? 'standard')
                          .toString()
                          .replaceAll('_', ' ');

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () {
                            _setSelectedTripMeta(bus);
                            context.push('/bus-details');
                          },
                          borderRadius: BorderRadius.circular(18),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    (bus['operator_name'] ?? 'Operator')
                                        .toString(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                            fontWeight: FontWeight.w800)),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    Chip(
                                        label: Text((bus['bus_type'] ?? 'Bus')
                                            .toString())),
                                    Chip(
                                        label: Text(
                                            'Bus ${bus['bus_number'] ?? bus['bus_id'] ?? '-'}')),
                                    Chip(label: Text(serviceType)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(_timeOnly(
                                        bus['departure_time']?.toString())),
                                    Text('On-time',
                                        style: TextStyle(
                                            color: AppColors.textSecondary)),
                                    Text(_timeOnly(
                                        bus['arrival_time']?.toString())),
                                  ],
                                ),
                                const Divider(height: 20),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'INR $fare',
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.primaryRed),
                                    ),
                                    Text(
                                        '${bus['seats_available'] ?? 0} seats • $distance km'),
                                    Row(
                                      children: [
                                        const Icon(Icons.star,
                                            color: Colors.amber, size: 18),
                                        Text('${bus['rating'] ?? 4.0}'),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Wrap(
                                        spacing: 8,
                                        children: const [
                                          Icon(Icons.wifi, size: 18),
                                          Icon(Icons.charging_station,
                                              size: 18),
                                          Icon(Icons.movie_filter_outlined,
                                              size: 18),
                                          Icon(Icons.water_drop_outlined,
                                              size: 18),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Bus photos',
                                      icon: const Icon(
                                          Icons.photo_camera_outlined),
                                      onPressed: () => _openGallery(bus),
                                    ),
                                    IconButton(
                                      tooltip: expanded
                                          ? 'Hide route timeline'
                                          : 'Show route timeline',
                                      icon: Icon(expanded
                                          ? Icons.keyboard_arrow_up
                                          : Icons.keyboard_arrow_down),
                                      onPressed: () =>
                                          _toggleTimeline(scheduleId),
                                    ),
                                  ],
                                ),
                                CheckboxListTile(
                                  value: comparing,
                                  onChanged: (value) =>
                                      _toggleCompare(scheduleId, value == true),
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Compare this bus'),
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                ),
                                if (expanded)
                                  _buildTimeline(timeline,
                                      loading: _timelineLoading
                                          .contains(scheduleId)),
                                if (expanded) const SizedBox(height: 8),
                                if (expanded)
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () {
                                        _setSelectedTripMeta(bus);
                                        context.push('/bus-details');
                                      },
                                      child: const Text('View Full Details'),
                                    ),
                                  ),
                              ],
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
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('You can compare up to 3 buses at a time')),
          );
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
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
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
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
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
            padding: const EdgeInsets.all(12),
            children: [
              Text('Compare Buses',
                  style: Theme.of(ctx)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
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
              const SizedBox(height: 8),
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

  Widget _loadingSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 140,
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(18)),
        ),
      ),
    );
  }
}
