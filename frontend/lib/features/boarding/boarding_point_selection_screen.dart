import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/app_session.dart';
import '../../core/services/bus_api_service.dart';

class BoardingPointSelectionScreen extends StatefulWidget {
  const BoardingPointSelectionScreen({super.key});

  @override
  State<BoardingPointSelectionScreen> createState() => _BoardingPointSelectionScreenState();
}

class _BoardingPointSelectionScreenState extends State<BoardingPointSelectionScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _busApi = BusApiService();
  String? selectedBoarding;
  String? selectedDropping;
  List<dynamic> boarding = const [];
  List<dynamic> dropping = const [];
  String _boardingSearch = '';
  String _droppingSearch = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${AppSession.source} -> ${AppSession.destination}'),
        bottom: TabBar(controller: _tabController, tabs: const [Tab(text: 'Boarding points'), Tab(text: 'Dropping points')]),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _PointList(
            points: _filtered(boarding, _boardingSearch),
            groupValue: selectedBoarding,
            onChanged: _onBoardingChanged,
            searchHint: 'Search boarding point',
            onSearchChanged: (value) => setState(() => _boardingSearch = value),
          ),
          _PointList(
            points: _filtered(_eligibleDropping(), _droppingSearch),
            groupValue: selectedDropping,
            onChanged: (value) => setState(() => selectedDropping = value),
            searchHint: 'Search dropping point',
            onSearchChanged: (value) => setState(() => _droppingSearch = value),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ElevatedButton(
            onPressed: selectedBoarding == null || selectedDropping == null
                ? null
                : () {
                    AppSession.boardingPointId = selectedBoarding;
                    AppSession.droppingPointId = selectedDropping;
                    context.push('/passenger-details');
                  },
            child: const Text('Continue'),
          ),
        ),
      ),
    );
  }

  Future<void> _load() async {
    final scheduleId = AppSession.selectedScheduleId;
    if (scheduleId == null) {
      return;
    }

    final result = await _busApi.boardingPoints(scheduleId);
    final boardingList = List<dynamic>.from(result['boarding'] ?? []);
    final droppingList = List<dynamic>.from(result['dropping'] ?? []);

    boardingList.sort((a, b) => _timeOf(a).compareTo(_timeOf(b)));
    droppingList.sort((a, b) => _timeOf(a).compareTo(_timeOf(b)));

    final suggestedBoarding = _pickNearestByName(boardingList, AppSession.source);
    final eligibleDropping = _eligibleDroppingFor(boardingId: suggestedBoarding, droppingList: droppingList);
    final suggestedDropping = _pickNearestByName(eligibleDropping, AppSession.destination)
        ?? (eligibleDropping.isNotEmpty ? Map<String, dynamic>.from(eligibleDropping.first as Map)['id']?.toString() : null);

    setState(() {
      boarding = boardingList;
      dropping = droppingList;
      selectedBoarding = suggestedBoarding ?? (boardingList.isNotEmpty ? Map<String, dynamic>.from(boardingList.first as Map)['id']?.toString() : null);
      selectedDropping = suggestedDropping;
    });
  }

  void _onBoardingChanged(String? value) {
    setState(() {
      selectedBoarding = value;
      final eligible = _eligibleDropping();
      final stillValid = eligible.any((item) => Map<String, dynamic>.from(item as Map)['id']?.toString() == selectedDropping);
      if (!stillValid) {
        selectedDropping = eligible.isNotEmpty ? Map<String, dynamic>.from(eligible.first as Map)['id']?.toString() : null;
      }
    });
  }

  List<dynamic> _eligibleDropping() {
    return _eligibleDroppingFor(boardingId: selectedBoarding, droppingList: dropping);
  }

  List<dynamic> _eligibleDroppingFor({required String? boardingId, required List<dynamic> droppingList}) {
    if (boardingId == null) {
      return droppingList;
    }
    final boardingItem = boarding.where((item) => Map<String, dynamic>.from(item as Map)['id']?.toString() == boardingId).toList();
    if (boardingItem.isEmpty) {
      return droppingList;
    }
    final boardingTime = _timeOf(boardingItem.first);
    return droppingList.where((item) => _timeOf(item).isAfter(boardingTime)).toList();
  }

  String? _pickNearestByName(List<dynamic> list, String term) {
    final needle = term.toLowerCase();
    for (final item in list) {
      final name = Map<String, dynamic>.from(item as Map)['stop_name']?.toString().toLowerCase() ?? '';
      if (name.contains(needle)) {
        return Map<String, dynamic>.from(item)['id']?.toString();
      }
    }
    return null;
  }

  DateTime _timeOf(dynamic point) {
    final map = Map<String, dynamic>.from(point as Map);
    return DateTime.tryParse(map['stop_time']?.toString() ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  List<dynamic> _filtered(List<dynamic> points, String query) {
    final term = query.trim().toLowerCase();
    if (term.isEmpty) {
      return points;
    }
    return points.where((item) {
      final map = Map<String, dynamic>.from(item as Map);
      final name = map['stop_name']?.toString().toLowerCase() ?? '';
      final address = map['address']?.toString().toLowerCase() ?? '';
      return name.contains(term) || address.contains(term);
    }).toList();
  }
}

class _PointList extends StatelessWidget {
  final List<dynamic> points;
  final String? groupValue;
  final ValueChanged<String?> onChanged;
  final String searchHint;
  final ValueChanged<String> onSearchChanged;

  const _PointList({
    required this.points,
    required this.groupValue,
    required this.onChanged,
    required this.searchHint,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        TextField(
          onChanged: onSearchChanged,
          decoration: InputDecoration(
            hintText: searchHint,
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 10),
        ...points.map((raw) {
          final point = Map<String, dynamic>.from(raw as Map);
          final id = point['id']?.toString() ?? '';
          final stopName = point['stop_name']?.toString() ?? '-';
          final address = point['address']?.toString() ?? '-';
          final time = point['stop_time']?.toString() ?? '-';
          return Card(
            child: RadioListTile<String>(
              value: id,
              groupValue: groupValue,
              onChanged: onChanged,
              title: Text(stopName),
              subtitle: Text('$address\n$time'),
              isThreeLine: true,
            ),
          );
        }),
      ],
    );
  }
}
