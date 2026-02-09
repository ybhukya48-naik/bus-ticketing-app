import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // For date formatting
import 'package:bus_ticketing_app/l10n/app_localizations.dart';
import 'package:bus_ticketing_app/bus_list_screen.dart';
import 'package:bus_ticketing_app/services/stop_service.dart';
import 'package:bus_ticketing_app/models/bus_stop.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final TextEditingController _originController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  DateTime? _selectedDate;
  int _passengers = 1;
  List<BusStop> _allStops = [];
  bool _isLoadingStops = true;

  @override
  void initState() {
    super.initState();
    _fetchStops();
  }

  Future<void> _fetchStops() async {
    try {
      final stops = await StopService().fetchStops();
      if (!mounted) return;
      setState(() {
        _allStops = stops..sort((a, b) => a.stopName.compareTo(b.stopName));
        _isLoadingStops = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingStops = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.failedToLoadStops(e.toString()))),
      );
    }
  }

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _searchBuses() {
    final String origin = _originController.text;
    final String destination = _destinationController.text;
    final String? date = _selectedDate != null ? DateFormat('yyyy-MM-dd').format(_selectedDate!) : null;

    if (origin.isEmpty || destination.isEmpty || date == null) {
      // Show an error or a snackbar if fields are not filled
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.pleaseFillDetails)),
      );
      return;
    }

    // Here you would typically send these details to your backend to search for buses.
    // For now, we'll just print them.
    Navigator.push(context, MaterialPageRoute(builder: (context) => BusListScreen(
      origin: origin,
      destination: destination,
      date: date,
    )));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(
          l10n.bookATicket,
          style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _isLoadingStops
                      ? Center(child: CircularProgressIndicator(color: colorScheme.primary))
                      : Autocomplete<String>(
                          optionsBuilder: (TextEditingValue textEditingValue) {
                            if (textEditingValue.text.isEmpty) {
                              return const Iterable<String>.empty();
                            }
                            return _allStops
                                .where((stop) => stop.stopName
                                    .toLowerCase()
                                    .contains(textEditingValue.text.toLowerCase()))
                                .map((stop) => stop.stopName);
                          },
                          onSelected: (String selection) {
                            _originController.text = selection;
                          },
                          fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                            if (_originController.text.isNotEmpty && controller.text.isEmpty) {
                              controller.text = _originController.text;
                            }
                            controller.addListener(() {
                              _originController.text = controller.text;
                            });
                            return TextField(
                              controller: controller,
                              focusNode: focusNode,
                              style: TextStyle(color: colorScheme.onSurface),
                              decoration: InputDecoration(
                                labelText: l10n.origin,
                                labelStyle: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.6)),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                filled: true,
                                fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                                prefixIcon: Icon(Icons.location_on_rounded, color: colorScheme.primary),
                              ),
                            );
                          },
                        ),
                  const SizedBox(height: 20.0),
                  _isLoadingStops
                      ? const SizedBox.shrink()
                      : Autocomplete<String>(
                          optionsBuilder: (TextEditingValue textEditingValue) {
                            if (textEditingValue.text.isEmpty) {
                              return const Iterable<String>.empty();
                            }
                            return _allStops
                                .where((stop) => stop.stopName
                                    .toLowerCase()
                                    .contains(textEditingValue.text.toLowerCase()))
                                .map((stop) => stop.stopName);
                          },
                          onSelected: (String selection) {
                            _destinationController.text = selection;
                          },
                          fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                            if (_destinationController.text.isNotEmpty && controller.text.isEmpty) {
                              controller.text = _destinationController.text;
                            }
                            controller.addListener(() {
                              _destinationController.text = controller.text;
                            });
                            return TextField(
                              controller: controller,
                              focusNode: focusNode,
                              style: TextStyle(color: colorScheme.onSurface),
                              decoration: InputDecoration(
                                labelText: l10n.destination,
                                labelStyle: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.6)),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                filled: true,
                                fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                                prefixIcon: Icon(Icons.location_on_rounded, color: colorScheme.primary),
                              ),
                            );
                          },
                        ),
                  const SizedBox(height: 20.0),
                  GestureDetector(
                    onTap: () => _selectDate(context),
                    child: AbsorbPointer(
                      child: TextField(
                        style: TextStyle(color: colorScheme.onSurface),
                        decoration: InputDecoration(
                          labelText: _selectedDate == null
                              ? l10n.selectDate
                              : DateFormat('yyyy-MM-dd').format(_selectedDate!),
                          labelStyle: TextStyle(
                            color: _selectedDate == null 
                                ? colorScheme.onSurface.withValues(alpha: 0.6)
                                : colorScheme.onSurface,
                            fontWeight: _selectedDate == null ? FontWeight.normal : FontWeight.bold,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                          prefixIcon: Icon(Icons.calendar_today_rounded, color: colorScheme.primary),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32.0),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.passengers,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _passengers.toString(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: colorScheme.primary,
                          inactiveTrackColor: colorScheme.primary.withValues(alpha: 0.1),
                          thumbColor: colorScheme.primary,
                          overlayColor: colorScheme.primary.withValues(alpha: 0.2),
                          trackHeight: 4,
                        ),
                        child: Slider(
                          value: _passengers.toDouble(),
                          min: 1,
                          max: 10,
                          divisions: 9,
                          onChanged: (double value) {
                            setState(() {
                              _passengers = value.round();
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40.0),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: _searchBuses,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        foregroundColor: colorScheme.onPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            l10n.searchBuses.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(Icons.search_rounded, size: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}