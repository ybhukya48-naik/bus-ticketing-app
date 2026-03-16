import 'package:flutter/material.dart';

import '../../core/services/admin_api_service.dart';
import '../../core/services/app_session.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _service = AdminApiService();
  bool _loading = true;
  Map<String, dynamic>? _dashboard;
  List<dynamic> _bookings = const [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth > 900;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: wide ? 2 : 1,
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _metricCard('Total Bookings', '${_dashboard?['totalBookings'] ?? 0}'),
                                  _metricCard('Active Users', '${_dashboard?['activeUsers'] ?? 0}'),
                                  _metricCard('Revenue View', 'Live'),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text('Recent Bookings', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 8),
                              ..._bookings.take(15).map((b) {
                                final map = Map<String, dynamic>.from(b as Map);
                                return Card(
                                  child: ListTile(
                                    title: Text(map['booking_id']?.toString() ?? '-'),
                                    subtitle: Text('Fare: INR ${map['total_fare']}\nStatus: ${map['status']}'),
                                    isThreeLine: true,
                                  ),
                                );
                              }),
                            ],
                          ),
                        )
                      ],
                    );
                  },
                ),
    );
  }

  Widget _metricCard(String title, String value) {
    return SizedBox(
      width: 200,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _loadData() async {
    final token = AppSession.adminToken;
    if (token == null) {
      setState(() {
        _loading = false;
        _error = 'Not logged in as admin.';
      });
      return;
    }

    try {
      final data = await _service.dashboard(token);
      final bookingList = await _service.bookings(token);
      setState(() {
        _dashboard = data;
        _bookings = bookingList;
      });
    } catch (_) {
      setState(() {
        _error = 'Failed to load dashboard. Check backend/auth.';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }
}
