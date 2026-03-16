import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/app_session.dart';
import '../../core/services/parcel_api_service.dart';
import '../../core/widgets/app_notification.dart';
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
      appBar: AppBar(title: const Text('Parcel & Cargo')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
        children: [
          // Hero banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0B1B5C), Color(0xFF1E40AF), Color(0xFF3B82F6)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.local_shipping_rounded,
                          color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Send Parcels via Bus Network',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Same-day & next-day delivery across cities',
                            style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _HeroBadge(icon: Icons.speed, label: 'Fast'),
                    const SizedBox(width: 8),
                    _HeroBadge(icon: Icons.verified_user, label: 'Secure'),
                    const SizedBox(width: 8),
                    _HeroBadge(icon: Icons.savings, label: 'Affordable'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Quick actions grid
          Row(
            children: [
              Expanded(
                child: _QuickActionTile(
                  icon: Icons.inventory_2_rounded,
                  label: 'Book Parcel',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0B1B5C), Color(0xFF1E40AF)],
                  ),
                  onTap: _bookParcel,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionTile(
                  icon: Icons.location_searching_rounded,
                  label: 'Track Shipment',
                  gradient: const LinearGradient(
                    colors: [Color(0xFFD97706), Color(0xFFE8A523)],
                  ),
                  onTap: _trackParcel,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _QuickActionTile(
                  icon: Icons.inventory_rounded,
                  label: 'My Parcels',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2196F3), Color(0xFF3B82F6)],
                  ),
                  onTap: _openMyParcels,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionTile(
                  icon: Icons.price_change_rounded,
                  label: 'Check Price',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF059669), Color(0xFF10B981)],
                  ),
                  onTap: _checkPricing,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // How it works section
          Text('How it works',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _StepRow(
                    step: '1',
                    title: 'Book & Pack',
                    subtitle: 'Enter details, get pricing, and confirm booking',
                    color: AppColors.primaryNavy,
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 14),
                    child: Divider(height: 16),
                  ),
                  _StepRow(
                    step: '2',
                    title: 'Drop at Counter',
                    subtitle: 'Hand over parcel at the nearest pickup point',
                    color: AppColors.accentGold,
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 14),
                    child: Divider(height: 16),
                  ),
                  _StepRow(
                    step: '3',
                    title: 'Track & Receive',
                    subtitle: 'Live tracking until delivery at destination',
                    color: AppColors.success,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Features row
          Text('Why Transitra Parcels?',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _FeatureMiniCard(
                  icon: Icons.flash_on,
                  title: 'Same Day',
                  subtitle: 'Express delivery',
                  color: AppColors.accentGold,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _FeatureMiniCard(
                  icon: Icons.shield,
                  title: 'Insured',
                  subtitle: 'Up to INR 5000',
                  color: AppColors.primaryNavy,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _FeatureMiniCard(
                  icon: Icons.gps_fixed,
                  title: 'Live Track',
                  subtitle: 'Real-time GPS',
                  color: AppColors.success,
                ),
              ),
            ],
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
        AppNotification.show(context,
            message: 'No parcel bookings found yet.',
            type: NotificationType.info);
        return;
      }

      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => SafeArea(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
            itemCount: parcels.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (_, index) {
              final item =
                  Map<String, dynamic>.from(parcels[index] as Map);
              final parcelId =
                  item['parcel_id']?.toString() ?? '-';
              final status =
                  item['tracking_status']?.toString() ?? 'unknown';
              final route =
                  item['bus_route']?.toString() ?? 'N/A';
              final isDelivered = status.toLowerCase() == 'delivered';
              final statusColor = isDelivered
                  ? AppColors.success
                  : status.toLowerCase() == 'in_transit'
                      ? AppColors.skyBlue
                      : AppColors.accentGold;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: statusColor.withAlpha(20),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          isDelivered
                              ? Icons.check_circle
                              : Icons.local_shipping,
                          color: statusColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Parcel #$parcelId',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13)),
                            const SizedBox(height: 2),
                            Text(route,
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: statusColor.withAlpha(20),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              status.replaceAll('_', ' '),
                              style: TextStyle(
                                  color: statusColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(height: 4),
                          GestureDetector(
                            onTap: () async {
                              Navigator.pop(context);
                              final tracked = await _parcelService
                                  .trackParcel(parcelId);
                              if (!mounted) {
                                return;
                              }
                              final trackedStatus =
                                  tracked['tracking_status']
                                          ?.toString() ??
                                      'unknown';
                              AppNotification.show(context,
                                  message:
                                      'Parcel $parcelId: $trackedStatus',
                                  type: NotificationType.info);
                            },
                            child: Text('Track',
                                style: TextStyle(
                                    color: AppColors.primaryNavy,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12)),
                          ),
                        ],
                      ),
                    ],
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
      AppNotification.show(context,
          message: 'Could not load parcel history: $error',
          type: NotificationType.error);
    }
  }

  Future<void> _bookParcel() async {
    if (!mounted) {
      return;
    }

    final senderCtrl =
        TextEditingController(text: AppSession.userName ?? '');
    final receiverCtrl = TextEditingController();
    final pickupCtrl =
        TextEditingController(text: AppSession.source);
    final destinationCtrl =
        TextEditingController(text: AppSession.destination);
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
                  decoration:
                      const InputDecoration(labelText: 'Sender Name')),
              const SizedBox(height: 6),
              TextField(
                  controller: receiverCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Receiver Name')),
              const SizedBox(height: 6),
              TextField(
                  controller: pickupCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Pickup Location')),
              const SizedBox(height: 6),
              TextField(
                  controller: destinationCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Destination Location')),
              const SizedBox(height: 6),
              TextField(
                controller: weightCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    const InputDecoration(labelText: 'Weight (kg)'),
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

    final senderName = senderCtrl.text.trim();
    final receiverName = receiverCtrl.text.trim();
    final pickupLocation = pickupCtrl.text.trim();
    final destinationLocation = destinationCtrl.text.trim();
    final weight = double.tryParse(weightCtrl.text.trim()) ?? 0;

    if (senderName.isEmpty || receiverName.isEmpty || pickupLocation.isEmpty || destinationLocation.isEmpty) {
      AppNotification.show(context,
          message: 'Please fill sender, receiver, pickup and destination.',
          type: NotificationType.warning);
      return;
    }

    if (weight <= 0) {
      AppNotification.show(context,
          message: 'Weight must be greater than zero.',
          type: NotificationType.warning);
      return;
    }

    try {
      final pricing = await _parcelService.estimatePricing(
        weightKg: weight,
        pickupLocation: pickupLocation,
        destinationLocation: destinationLocation,
      );
      final booking = await _parcelService.bookParcel(
        token: AppSession.userToken,
        senderName: senderName,
        receiverName: receiverName,
        pickupLocation: pickupLocation,
        destinationLocation: destinationLocation,
        weightKg: weight,
        busRoute: pricing['busRoute']?.toString(),
        price: (pricing['estimatedPrice'] as num?)?.toDouble(),
      );

      if (!mounted) {
        return;
      }
      AppNotification.show(context,
          message:
              'Parcel booked. ID: ${booking['parcel_id'] ?? '-'}',
          type: NotificationType.success);
    } catch (error) {
      if (!mounted) {
        return;
      }
      AppNotification.show(context,
          message: 'Could not book parcel: $error',
          type: NotificationType.error);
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
              onPressed: () =>
                  Navigator.pop(dialogContext, idCtrl.text.trim()),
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
      final status =
          parcel['tracking_status']?.toString() ?? 'unknown';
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
      AppNotification.show(context,
          message: 'Tracking failed: $error',
          type: NotificationType.error);
    }
  }

  Future<void> _checkPricing() async {
    final pickupCtrl =
        TextEditingController(text: AppSession.source);
    final destinationCtrl =
        TextEditingController(text: AppSession.destination);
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
                decoration:
                    const InputDecoration(labelText: 'Pickup')),
            const SizedBox(height: 6),
            TextField(
                controller: destinationCtrl,
                decoration:
                    const InputDecoration(labelText: 'Destination')),
            const SizedBox(height: 6),
            TextField(
              controller: weightCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration:
                  const InputDecoration(labelText: 'Weight (kg)'),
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
      AppNotification.show(context,
          message: 'Estimated fare: INR $price',
          type: NotificationType.info);
    } catch (error) {
      if (!mounted) {
        return;
      }
      AppNotification.show(context,
          message: 'Could not estimate price: $error',
          type: NotificationType.error);
    }
  }
}

class _HeroBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(20),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withAlpha(30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.accentGold, size: 14),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Gradient gradient;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border, width: 0.5),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withAlpha(8),
                blurRadius: 8,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(height: 8),
            Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final String step;
  final String title;
  final String subtitle;
  final Color color;

  const _StepRow({
    required this.step,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withAlpha(20),
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(step,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 13)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13)),
              Text(subtitle,
                  style: TextStyle(
                      color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}

class _FeatureMiniCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _FeatureMiniCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 6),
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 12)),
          const SizedBox(height: 1),
          Text(subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.textSecondary, fontSize: 10)),
        ],
      ),
    );
  }
}
