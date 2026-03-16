import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/app_session.dart';
import '../../core/services/bus_api_service.dart';

class CitySearchScreen extends StatefulWidget {
  final String field;

  const CitySearchScreen({super.key, required this.field});

  @override
  State<CitySearchScreen> createState() => _CitySearchScreenState();
}

class _CitySearchScreenState extends State<CitySearchScreen> {
  final _service = BusApiService();
  final _controller = TextEditingController();
  List<String> _allCities = const [];
  List<String> _filteredCities = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCities();
    _controller.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _controller.removeListener(_applyFilter);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadCities() async {
    try {
      final raw = await _service.searchableStops();
      final unique = <String>{};
      for (final item in raw) {
        final value = item.toString().trim();
        if (value.isNotEmpty) {
          unique.add(value);
        }
      }
      final list = unique.toList()
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      if (!mounted) {
        return;
      }
      setState(() {
        _allCities = list;
        _filteredCities = list;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      const fallback = [
        'Warangal',
        'Hanamkonda',
        'Kazipet',
        'Hyderabad',
        'Asifabad',
        'Vijayawada',
        'Karimnagar',
        'Bengaluru',
      ];
      setState(() {
        _allCities = fallback;
        _filteredCities = fallback;
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _applyFilter() {
    final term = _controller.text.trim().toLowerCase();
    if (term.isEmpty) {
      setState(() => _filteredCities = _allCities);
      return;
    }
    setState(() {
      _filteredCities =
          _allCities.where((c) => c.toLowerCase().contains(term)).toList();
    });
  }

  void _selectCity(String city) {
    if (widget.field == 'source') {
      AppSession.source = city;
    } else {
      AppSession.destination = city;
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search City')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        children: [
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: 'Search city',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  _controller.clear();
                  _applyFilter();
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('Available Stops',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 7),
          if (_loading)
            const Center(
                child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator()))
          else if (_filteredCities.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('No matching stops found'),
            )
          else
            ..._filteredCities.map(
              (city) => ListTile(
                title: Text(city),
                trailing: const Icon(Icons.north_west),
                onTap: () => _selectCity(city),
              ),
            ),
        ],
      ),
    );
  }
}
