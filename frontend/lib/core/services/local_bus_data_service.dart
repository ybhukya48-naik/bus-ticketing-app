import 'dart:convert';

import 'package:flutter/services.dart';

class LocalBusDataService {
  static final LocalBusDataService _instance = LocalBusDataService._internal();
  factory LocalBusDataService() => _instance;
  LocalBusDataService._internal();

  Map<String, dynamic>? _cache;

  Future<Map<String, dynamic>> _load() async {
    if (_cache != null) {
      return _cache!;
    }
    final raw = await rootBundle.loadString('bussesdata.json');
    _cache = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    return _cache!;
  }

  Future<List<dynamic>> search({
    required String source,
    required String destination,
    required String journeyDate,
  }) async {
    final dataset = await _load();
    final routes = List<Map<String, dynamic>>.from(
      (dataset['routes'] ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map)),
    );

    final normalizedSource = source.toLowerCase();
    final normalizedDestination = destination.toLowerCase();
    final stopMeta = await _stopMetaByName();

    final matches = <Map<String, dynamic>>[];

    for (final route in routes) {
      final origin = (route['origin'] ?? '').toString();
      final target = (route['destination'] ?? '').toString();
      final routeStops = List<String>.from(route['stops'] ?? const []);

      final sourceMatches = _matchesQuery(origin, normalizedSource, stopMeta) ||
          routeStops
              .any((stop) => _matchesQuery(stop, normalizedSource, stopMeta));
      final destinationMatches = _matchesQuery(
              target, normalizedDestination, stopMeta) ||
          routeStops.any(
              (stop) => _matchesQuery(stop, normalizedDestination, stopMeta));

      if (!sourceMatches || !destinationMatches) {
        continue;
      }

      final sourceIndex = _firstMatchIndex(
        routeStops,
        normalizedSource,
        stopMeta,
      );
      final destinationIndex = _firstMatchIndex(
        routeStops,
        normalizedDestination,
        stopMeta,
      );
      if (sourceIndex != -1 &&
          destinationIndex != -1 &&
          sourceIndex >= destinationIndex) {
        continue;
      }

      final services = List<Map<String, dynamic>>.from(
        (route['services'] ?? const [])
            .map((e) => Map<String, dynamic>.from(e as Map)),
      );

      for (final service in services) {
        final serviceId = (service['service_id'] ?? '').toString();
        if (serviceId.isEmpty) {
          continue;
        }

        final departure = _isoDateTime(
            journeyDate, service['departure']?.toString() ?? '06:00');
        var arrival = _isoDateTime(
            journeyDate, service['arrival']?.toString() ?? '07:00');
        if (arrival.compareTo(departure) < 0) {
          final nextDay =
              DateTime.parse(departure).add(const Duration(days: 1));
          final time = service['arrival']?.toString() ?? '07:00';
          arrival =
              '${nextDay.toIso8601String().substring(0, 10)}T${_normalizeTime(time)}:00';
        }

        final seatsAvailable = _toInt(service['seats_available'], 0);
        final fare = _toDouble(service['fare_inr'], 0);

        matches.add({
          'schedule_id': serviceId,
          'route_id': route['route_id']?.toString(),
          'bus_id': service['bus_id']?.toString(),
          'bus_number': service['bus_id']?.toString(),
          'operator_name': service['operator']?.toString() ?? 'Transitra',
          'bus_type': service['bus_type']?.toString() ?? 'Express',
          'departure_time': departure,
          'arrival_time': arrival,
          'base_fare': fare,
          'seats_available': seatsAvailable,
          'rating': _ratingFromType(service['bus_type']?.toString() ?? ''),
          'amenities': List<String>.from(service['amenities'] ?? const []),
          'source_city': origin,
          'destination_city': target,
          'distance_km': _toInt(route['distance_km'], 0),
          'service_type': service['service_type']?.toString() ?? 'stopping',
          'stops': routeStops,
        });
      }
    }

    matches.sort((a, b) {
      final fareA = _toDouble(a['base_fare'], 0);
      final fareB = _toDouble(b['base_fare'], 0);
      return fareA.compareTo(fareB);
    });

    return matches;
  }

  Future<List<Map<String, String>>> availableRouteSuggestions() async {
    final dataset = await _load();
    final routes = List<Map<String, dynamic>>.from(
      (dataset['routes'] ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map)),
    );

    final suggestions = <Map<String, String>>[];
    for (final route in routes) {
      final services = List<Map<String, dynamic>>.from(
        (route['services'] ?? const [])
            .map((e) => Map<String, dynamic>.from(e as Map)),
      );
      if (services.isEmpty) {
        continue;
      }
      final source = (route['origin'] ?? '').toString().trim();
      final destination = (route['destination'] ?? '').toString().trim();
      if (source.isEmpty || destination.isEmpty) {
        continue;
      }
      suggestions.add({'source': source, 'destination': destination});
    }
    return suggestions;
  }

  Future<Map<String, dynamic>> busDetails(String scheduleId) async {
    final found = await _findService(scheduleId);
    if (found == null) {
      return {};
    }

    final route = found['route']!;
    final service = found['service']!;

    return {
      'schedule_id': scheduleId,
      'route_id': route['route_id']?.toString(),
      'bus_id': service['bus_id']?.toString(),
      'bus_number': service['bus_id']?.toString(),
      'operator_name': service['operator']?.toString() ?? 'Transitra',
      'operator_rating': _ratingFromType(service['bus_type']?.toString() ?? ''),
      'bus_type': service['bus_type']?.toString() ?? 'Express',
      'amenities': List<String>.from(service['amenities'] ?? const []),
      'departure_time':
          _isoDateTime(_today(), service['departure']?.toString() ?? '06:00'),
      'arrival_time':
          _isoDateTime(_today(), service['arrival']?.toString() ?? '07:00'),
      'distance_km': _toInt(route['distance_km'], 0),
      'service_type': service['service_type']?.toString() ?? 'stopping',
      'source_city': route['origin']?.toString(),
      'destination_city': route['destination']?.toString(),
      'stops': List<String>.from(route['stops'] ?? const []),
      'fare_inr': _toDouble(service['fare_inr'], 0),
      'seats_total': _toInt(service['seats_total'], 0),
      'seats_available': _toInt(service['seats_available'], 0),
    };
  }

  Future<Map<String, dynamic>> seats(String scheduleId) async {
    final found = await _findService(scheduleId);
    if (found == null) {
      return const {
        'decks': {'lower': [], 'upper': []}
      };
    }

    final service = found['service']!;
    final seats = List<Map<String, dynamic>>.from(
      (service['seat_map'] ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map)),
    );

    final fare = _toDouble(service['fare_inr'], 0);
    final seatPrice =
        seats.isEmpty ? fare : (fare / seats.length).clamp(50, fare);

    final normalized = <Map<String, dynamic>>[];
    for (var i = 0; i < seats.length; i++) {
      final seat = seats[i];
      final seatId = (seat['seat_id'] ?? 'S${i + 1}').toString();
      final row = (i ~/ 4) + 1;
      final column = (i % 4) + 1;
      final rawStatus = (seat['status'] ?? 'available').toString();
      final status = rawStatus == 'ladies' ? 'female_reserved' : rawStatus;
      normalized.add({
        'seat_id': seatId,
        'row': row,
        'column': column,
        'status': status,
        'price': seatPrice.toStringAsFixed(0),
      });
    }

    return {
      'decks': {
        'lower': normalized,
        'upper': <Map<String, dynamic>>[],
      }
    };
  }

  Future<Map<String, dynamic>> boardingPoints(String scheduleId) async {
    final found = await _findService(scheduleId);
    if (found == null) {
      return const {'boarding': [], 'dropping': []};
    }

    final service = found['service']!;
    final route = found['route']!;

    final departure =
        _isoDateTime(_today(), service['departure']?.toString() ?? '06:00');
    final arrival =
        _isoDateTime(_today(), service['arrival']?.toString() ?? '07:00');

    final boardingNames =
        List<String>.from(service['boarding_points'] ?? const []);
    final droppingNames = List<String>.from(service['drop_points'] ?? const []);

    final boarding = <Map<String, dynamic>>[];
    final dropping = <Map<String, dynamic>>[];

    for (var i = 0; i < boardingNames.length; i++) {
      final name = boardingNames[i];
      final stopTime = DateTime.parse(departure).add(Duration(minutes: i * 12));
      boarding.add({
        'id': 'B-${scheduleId.toUpperCase()}-$i',
        'stop_name': name,
        'address': '${route['origin'] ?? 'Source'} side',
        'stop_time': stopTime.toIso8601String(),
      });
    }

    for (var i = 0; i < droppingNames.length; i++) {
      final name = droppingNames[i];
      final stopTime = DateTime.parse(arrival)
          .subtract(Duration(minutes: (droppingNames.length - i - 1) * 14));
      dropping.add({
        'id': 'D-${scheduleId.toUpperCase()}-$i',
        'stop_name': name,
        'address': '${route['destination'] ?? 'Destination'} side',
        'stop_time': stopTime.toIso8601String(),
      });
    }

    return {'boarding': boarding, 'dropping': dropping};
  }

  Future<List<dynamic>> searchableStops() async {
    final dataset = await _load();
    final stops = List<Map<String, dynamic>>.from(
      (dataset['stops'] ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map)),
    );

    final names = <String>{};
    for (final stop in stops) {
      final name = (stop['name'] ?? '').toString().trim();
      if (name.isNotEmpty) {
        names.add(name);
      }
    }

    final districts = List<Map<String, dynamic>>.from(
      (dataset['districts'] ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map)),
    );

    for (final district in districts) {
      final districtName = (district['name'] ?? '').toString().trim();
      if (districtName.isNotEmpty) {
        names.add(districtName);
      }
      final mandals = List<String>.from(district['mandals'] ?? const []);
      names.addAll(mandals);
    }

    names.add('Asifabad');

    final sorted = names.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return sorted;
  }

  Future<Map<String, Map<String, dynamic>>?> _findService(
      String scheduleId) async {
    final dataset = await _load();
    final routes = List<Map<String, dynamic>>.from(
      (dataset['routes'] ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map)),
    );

    for (final route in routes) {
      final services = List<Map<String, dynamic>>.from(
        (route['services'] ?? const [])
            .map((e) => Map<String, dynamic>.from(e as Map)),
      );
      for (final service in services) {
        if ((service['service_id'] ?? '').toString() == scheduleId) {
          return {'route': route, 'service': service};
        }
      }
    }
    return null;
  }

  Future<Map<String, Map<String, String>>> _stopMetaByName() async {
    final dataset = await _load();
    final stops = List<Map<String, dynamic>>.from(
      (dataset['stops'] ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map)),
    );
    final map = <String, Map<String, String>>{};
    for (final stop in stops) {
      final name = (stop['name'] ?? '').toString().trim().toLowerCase();
      if (name.isEmpty) {
        continue;
      }
      map[name] = {
        'district': (stop['district'] ?? '').toString().trim().toLowerCase(),
        'mandal': (stop['mandal'] ?? '').toString().trim().toLowerCase(),
      };
    }
    return map;
  }

  bool _matchesQuery(
    String location,
    String query,
    Map<String, Map<String, String>> stopMeta,
  ) {
    final normalizedLocation = location.toLowerCase();
    if (normalizedLocation.contains(query)) {
      return true;
    }
    final meta = stopMeta[normalizedLocation];
    if (meta == null) {
      return false;
    }
    return (meta['district'] ?? '').contains(query) ||
        (meta['mandal'] ?? '').contains(query);
  }

  int _firstMatchIndex(
    List<String> routeStops,
    String query,
    Map<String, Map<String, String>> stopMeta,
  ) {
    for (var i = 0; i < routeStops.length; i++) {
      if (_matchesQuery(routeStops[i], query, stopMeta)) {
        return i;
      }
    }
    return -1;
  }

  String _isoDateTime(String date, String time) {
    return '${_normalizeDate(date)}T${_normalizeTime(time)}:00';
  }

  String _normalizeDate(String date) {
    final parsed = DateTime.tryParse(date);
    if (parsed == null) {
      return _today();
    }
    return parsed.toIso8601String().substring(0, 10);
  }

  String _normalizeTime(String time) {
    final cleaned = time.trim();
    final parts = cleaned.split(':');
    if (parts.length < 2) {
      return '06:00';
    }
    final hh = parts[0].padLeft(2, '0');
    final mm = parts[1].padLeft(2, '0');
    return '$hh:$mm';
  }

  String _today() {
    final now = DateTime.now();
    return now.toIso8601String().substring(0, 10);
  }

  double _toDouble(dynamic value, double fallback) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? fallback;
  }

  int _toInt(dynamic value, int fallback) {
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  double _ratingFromType(String type) {
    final normalized = type.toLowerCase();
    if (normalized.contains('garuda') || normalized.contains('rajadhani')) {
      return 4.6;
    }
    if (normalized.contains('super luxury')) {
      return 4.4;
    }
    if (normalized.contains('express')) {
      return 4.2;
    }
    return 4.0;
  }
}
