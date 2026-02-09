import 'package:flutter/material.dart';
import 'package:bus_ticketing_app/l10n/app_localizations.dart';
import 'package:bus_ticketing_app/models/parcel.dart';
import 'package:bus_ticketing_app/services/parcel_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class ParcelBookingScreen extends StatefulWidget {
  const ParcelBookingScreen({super.key});

  @override
  State<ParcelBookingScreen> createState() => _ParcelBookingScreenState();
}

class _ParcelBookingScreenState extends State<ParcelBookingScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();
  final _senderNameController = TextEditingController();
  final _senderPhoneController = TextEditingController();
  final _receiverNameController = TextEditingController();
  final _receiverPhoneController = TextEditingController();
  final _originController = TextEditingController();
  final _destinationController = TextEditingController();
  final _weightController = TextEditingController();
  final _trackingController = TextEditingController();
  String? _selectedParcelType; // Removed initial 'Documents' to fix deprecated warning and allow validator to work
  bool _isSubmitting = false;
  bool _isTracking = false;
  Parcel? _trackedParcel;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _trackParcel() async {
    if (_trackingController.text.isEmpty) return;
    setState(() {
      _isTracking = true;
      _trackedParcel = null;
    });
    try {
      final result = await ParcelService().trackParcel(_trackingController.text);
      setState(() => _trackedParcel = result);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      setState(() => _isTracking = false);
    }
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final l10n = AppLocalizations.of(context)!;
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('jwt_token');

      if (token == null) {
        throw Exception('User not logged in');
      }

      final parcel = Parcel(
        senderName: _senderNameController.text,
        senderPhone: _senderPhoneController.text,
        receiverName: _receiverNameController.text,
        receiverPhone: _receiverPhoneController.text,
        origin: _originController.text,
        destination: _destinationController.text,
        weight: double.parse(_weightController.text),
        parcelType: _selectedParcelType!,
        bookingDate: DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
      );

      final result = await ParcelService().bookParcel(parcel, token);

      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.bookingSuccessful),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.trackingNumberLabel(result.trackingNumber!)),
                Text(l10n.priceLabelWithParam(result.price.toString())),
                const SizedBox(height: 10),
                Text(l10n.trackingNote, 
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  _tabController.animateTo(1); // Switch to tracking tab
                },
                child: Text(l10n.trackNow),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Go back to home
                },
                child: Text(l10n.ok),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showHistory(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => FutureBuilder<List<Parcel>>(
          future: _getHistory(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            final history = snapshot.data ?? [];
            if (history.isEmpty) {
              return Center(child: Text(l10n.noParcelBookings));
            }
            return ListView.builder(
              controller: scrollController,
              itemCount: history.length,
              itemBuilder: (context, index) {
                final parcel = history[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text('${parcel.origin} to ${parcel.destination}'),
                    subtitle: Text('Receiver: ${parcel.receiverName}\n${l10n.statusLabelWithParam(parcel.status ?? 'Pending')}\n${l10n.priceLabelWithParam(parcel.price?.toString() ?? '0.0')}'),
                    isThreeLine: true,
                    trailing: const Icon(Icons.local_shipping, color: Colors.blue),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<List<Parcel>> _getHistory() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('jwt_token');
    if (token == null) return [];
    return ParcelService().fetchParcelHistory(token);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.parcelService),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.bookParcel, icon: const Icon(Icons.add_box_rounded)),
            Tab(text: l10n.trackParcel, icon: const Icon(Icons.track_changes_rounded)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => _showHistory(context),
            tooltip: l10n.parcelHistory,
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildBookingForm(l10n),
          _buildTrackingTab(l10n),
        ],
      ),
    );
  }

  Widget _buildBookingForm(AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.senderDetails, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextFormField(
              controller: _senderNameController,
              decoration: InputDecoration(labelText: l10n.senderName),
              validator: (v) => v!.isEmpty ? l10n.requiredField : null,
            ),
            TextFormField(
              controller: _senderPhoneController,
              decoration: InputDecoration(labelText: l10n.senderPhone),
              keyboardType: TextInputType.phone,
              validator: (v) => v!.isEmpty ? l10n.requiredField : null,
            ),
            const SizedBox(height: 20),
            Text(l10n.receiverDetails, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextFormField(
              controller: _receiverNameController,
              decoration: InputDecoration(labelText: l10n.receiverName),
              validator: (v) => v!.isEmpty ? l10n.requiredField : null,
            ),
            TextFormField(
              controller: _receiverPhoneController,
              decoration: InputDecoration(labelText: l10n.receiverPhone),
              keyboardType: TextInputType.phone,
              validator: (v) => v!.isEmpty ? l10n.requiredField : null,
            ),
            const SizedBox(height: 20),
            Text(l10n.parcelDetails, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextFormField(
              controller: _originController,
              decoration: InputDecoration(labelText: l10n.originCity),
              validator: (v) => v!.isEmpty ? l10n.requiredField : null,
            ),
            TextFormField(
              controller: _destinationController,
              decoration: InputDecoration(labelText: l10n.destinationCity),
              validator: (v) => v!.isEmpty ? l10n.requiredField : null,
            ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _weightController,
                    decoration: InputDecoration(labelText: l10n.weightKg),
                    keyboardType: TextInputType.number,
                    validator: (v) => v!.isEmpty ? l10n.requiredField : null,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedParcelType,
                      decoration: InputDecoration(labelText: l10n.parcelType),
                      items: [
                        DropdownMenuItem(value: 'Documents', child: Text(l10n.documents)),
                        DropdownMenuItem(value: 'Electronics', child: Text(l10n.electronics)),
                        DropdownMenuItem(value: 'Fragile', child: Text(l10n.fragile)),
                        DropdownMenuItem(value: 'Others', child: Text(l10n.others)),
                      ],
                      onChanged: (v) => setState(() => _selectedParcelType = v),
                      validator: (v) => v == null ? l10n.requiredField : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(l10n.bookParcelNow, style: const TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackingTab(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          TextField(
            controller: _trackingController,
            decoration: InputDecoration(
              labelText: l10n.enterTrackingNumber,
              hintText: l10n.trackingHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.arrow_forward),
                onPressed: _trackParcel,
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          const SizedBox(height: 32),
          if (_isTracking)
            const CircularProgressIndicator()
          else if (_trackedParcel != null)
            _buildTrackingCard(l10n)
          else
            Text(l10n.enterTrackingToSeeStatus),
        ],
      ),
    );
  }

  Widget _buildTrackingCard(AppLocalizations l10n) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.trackingStatus(_trackedParcel!.status ?? 'Pending'), 
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue)),
                const Icon(Icons.local_shipping, color: Colors.blue),
              ],
            ),
            const Divider(height: 32),
            _buildInfoRow(l10n.senderLabel, _trackedParcel!.senderName),
            _buildInfoRow(l10n.receiverLabel, _trackedParcel!.receiverName),
            _buildInfoRow(l10n.routeLabel, '${_trackedParcel!.origin} → ${_trackedParcel!.destination}'),
            _buildInfoRow(l10n.typeLabelParcel, _trackedParcel!.parcelType),
            _buildInfoRow(l10n.weightLabel, '${_trackedParcel!.weight} kg'),
            _buildInfoRow(l10n.bookedOnLabel, _trackedParcel!.bookingDate ?? 'N/A'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
