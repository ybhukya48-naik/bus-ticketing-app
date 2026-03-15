import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/app_session.dart';
import '../../core/services/parcel_api_service.dart';
import '../../core/widgets/auth_gate.dart';

class ParcelScreen extends StatefulWidget {
  const ParcelScreen({super.key});

  @override
  State<ParcelScreen> createState() => _ParcelScreenState();
}

class _ParcelScreenState extends State<ParcelScreen> {
  final ParcelApiService _parcelService = ParcelApiService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Parcel & Cargo Services')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: Color(0x22FFFFFF),
                  child:
                      Icon(Icons.local_shipping_outlined, color: Colors.white),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Move Parcels Through Transitra',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 18),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Leverage bus cargo capacity for same-day and next-day delivery.',
                        style: TextStyle(color: Color(0xE6FFFFFF)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _ActionCard(
            title: 'Send Parcel via Bus',
            subtitle:
                'Create a shipment, add sender and receiver details, and pay securely.',
            icon: Icons.inventory_2_outlined,
            cta: 'Book Parcel',
            onPressed: _bookParcel,
          ),
          _ActionCard(
            title: 'Track Parcel',
            subtitle:
                'Use shipment ID and get live movement updates across pickup points.',
            icon: Icons.location_searching_outlined,
            cta: 'Track Shipment',
            iconColor: AppColors.accentGold,
            onPressed: _trackParcel,
          ),
          _ActionCard(
            title: 'My Parcels',
            subtitle:
                'See all your recent parcel bookings and quickly track any shipment.',
            icon: Icons.inventory_outlined,
            cta: 'Open My Parcels',
            iconColor: AppColors.skyBlue,
            onPressed: _openMyParcels,
          ),
          _ActionCard(
            title: 'Parcel Pricing',
            subtitle:
                'Estimate fare by weight, route, and delivery speed before booking.',
            icon: Icons.price_change_outlined,
            cta: 'Check Pricing',
            iconColor: AppColors.accentGold,
            onPressed: _checkPricing,
          ),
        ],
      ),
    );
  }

  Future<void> _openMyParcels() async {
    final ok = await ensureLoggedIn(context, actionLabel: 'parcel history');
    if (!mounted || !ok) {
      return;
    }

    try {
      final token = AppSession.userToken;
      if (token == null) {
        throw Exception('Please login to continue');
      }

      final parcels = await _parcelService.userParcels(token);
      if (!mounted) {
        return;
      }

      if (parcels.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No parcel bookings found yet.')),
        );
        return;
      }

      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => SafeArea(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            itemCount: parcels.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, index) {
              final item = Map<String, dynamic>.from(parcels[index] as Map);
              final parcelId = item['parcel_id']?.toString() ?? '-';
              final status = item['tracking_status']?.toString() ?? 'unknown';
              final route = item['bus_route']?.toString() ?? 'N/A';
              return Card(
                child: ListTile(
                  title: Text('Parcel $parcelId'),
                  subtitle: Text('Status: $status\n$route'),
                  isThreeLine: true,
                  trailing: TextButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      final tracked =
                          await _parcelService.trackParcel(parcelId);
                      if (!mounted) {
                        return;
                      }
                      final trackedStatus =
                          tracked['tracking_status']?.toString() ?? 'unknown';
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(
                                'Parcel $parcelId status: $trackedStatus')),
                      );
                    },
                    child: const Text('Track'),
                  ),
                ),
              );
            },
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load parcel history: $error')),
      );
    }
  }

  Future<void> _bookParcel() async {
    final ok = await ensureLoggedIn(context, actionLabel: 'parcel booking');
    if (!mounted || !ok) {
      return;
    }

    final senderCtrl = TextEditingController(text: AppSession.userName ?? '');
    final receiverCtrl = TextEditingController();
    final pickupCtrl = TextEditingController(text: AppSession.source);
    final destinationCtrl = TextEditingController(text: AppSession.destination);
    final weightCtrl = TextEditingController(text: '1.5');

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Book Parcel'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: senderCtrl,
                  decoration: const InputDecoration(labelText: 'Sender Name')),
              const SizedBox(height: 8),
              TextField(
                  controller: receiverCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Receiver Name')),
              const SizedBox(height: 8),
              TextField(
                  controller: pickupCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Pickup Location')),
              const SizedBox(height: 8),
              TextField(
                  controller: destinationCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Destination Location')),
              const SizedBox(height: 8),
              TextField(
                controller: weightCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Weight (kg)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Create')),
        ],
      ),
    );

    if (submitted != true || !mounted) {
      return;
    }

    try {
      final token = AppSession.userToken;
      if (token == null) {
        throw Exception('Please login to continue');
      }
      final weight = double.tryParse(weightCtrl.text.trim()) ?? 0;
      final pricing = await _parcelService.estimatePricing(
        weightKg: weight,
        pickupLocation: pickupCtrl.text.trim(),
        destinationLocation: destinationCtrl.text.trim(),
      );
      final booking = await _parcelService.bookParcel(
        token: token,
        senderName: senderCtrl.text.trim(),
        receiverName: receiverCtrl.text.trim(),
        pickupLocation: pickupCtrl.text.trim(),
        destinationLocation: destinationCtrl.text.trim(),
        weightKg: weight,
        busRoute: pricing['busRoute']?.toString(),
        price: (pricing['estimatedPrice'] as num?)?.toDouble(),
      );

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Parcel booked. ID: ${booking['parcel_id'] ?? '-'}')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not book parcel: $error')),
      );
    }
  }

  Future<void> _trackParcel() async {
    final idCtrl = TextEditingController();
    final parcelId = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Track Parcel'),
        content: TextField(
          controller: idCtrl,
          decoration: const InputDecoration(labelText: 'Parcel ID'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, idCtrl.text.trim()),
              child: const Text('Track')),
        ],
      ),
    );

    if (parcelId == null || parcelId.isEmpty || !mounted) {
      return;
    }

    try {
      final parcel = await _parcelService.trackParcel(parcelId);
      if (!mounted) {
        return;
      }
      final status = parcel['tracking_status']?.toString() ?? 'unknown';
      final route = parcel['bus_route']?.toString() ?? 'N/A';
      showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('Parcel $parcelId'),
          content: Text('Status: $status\nRoute: $route'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'))
          ],
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tracking failed: $error')),
      );
    }
  }

  Future<void> _checkPricing() async {
    final pickupCtrl = TextEditingController(text: AppSession.source);
    final destinationCtrl = TextEditingController(text: AppSession.destination);
    final weightCtrl = TextEditingController(text: '1');

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Parcel Pricing'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: pickupCtrl,
                decoration: const InputDecoration(labelText: 'Pickup')),
            const SizedBox(height: 8),
            TextField(
                controller: destinationCtrl,
                decoration: const InputDecoration(labelText: 'Destination')),
            const SizedBox(height: 8),
            TextField(
              controller: weightCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Weight (kg)'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Estimate')),
        ],
      ),
    );

    if (ok != true || !mounted) {
      return;
    }

    try {
      final estimate = await _parcelService.estimatePricing(
        weightKg: double.tryParse(weightCtrl.text.trim()) ?? 0,
        pickupLocation: pickupCtrl.text.trim(),
        destinationLocation: destinationCtrl.text.trim(),
      );
      if (!mounted) {
        return;
      }
      final price = estimate['estimatedPrice'];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Estimated fare: INR $price')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not estimate price: $error')),
      );
    }
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String cta;
  final Color iconColor;
  final VoidCallback onPressed;

  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.cta,
    this.iconColor = AppColors.primaryNavy,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFEAF1FF),
                  child: Icon(icon, color: iconColor),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(subtitle,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryNavy,
                ),
                onPressed: onPressed,
                child: Text(cta),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
