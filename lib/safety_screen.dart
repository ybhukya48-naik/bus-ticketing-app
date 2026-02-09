import 'package:flutter/material.dart';
import 'package:bus_ticketing_app/l10n/app_localizations.dart';

class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.safetySecurity),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(colorScheme, l10n),
            const SizedBox(height: 32),
            _buildEmergencyContact(context, colorScheme, l10n),
            const SizedBox(height: 24),
            _buildSafetyFeatures(colorScheme, l10n),
            const SizedBox(height: 32),
            _buildSafetyTipCard(colorScheme, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ColorScheme colorScheme, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.teal.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.security_rounded, color: Colors.teal, size: 48),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.safetyPriority,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.safetySubtitle,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildEmergencyContact(BuildContext context, ColorScheme colorScheme, AppLocalizations l10n) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.contact_phone_rounded, color: Colors.red),
                const SizedBox(width: 12),
                Text(
                  l10n.emergencyContact,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              l10n.emergencyDesc,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            TextField(
              decoration: InputDecoration(
                hintText: l10n.addPhoneNumber,
                prefixIcon: const Icon(Icons.add_call),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(l10n.updateContact),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSafetyFeatures(ColorScheme colorScheme, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.activeFeatures,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildFeatureToggle(
          Icons.share_location_rounded,
          l10n.shareLiveLocation,
          l10n.shareLocationDesc,
          true,
        ),
        const SizedBox(height: 16),
        _buildFeatureToggle(
          Icons.woman_rounded,
          l10n.womenSafetyMode,
          l10n.womenSafetyDesc,
          true,
        ),
        const SizedBox(height: 16),
        _buildFeatureToggle(
          Icons.notifications_active_rounded,
          l10n.arrivalAlerts,
          l10n.arrivalAlertsDesc,
          true,
        ),
      ],
    );
  }

  Widget _buildFeatureToggle(IconData icon, String title, String subtitle, bool value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.teal),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(subtitle, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: (v) {},
          activeThumbColor: Colors.teal,
          activeTrackColor: Colors.teal.withValues(alpha: 0.5),
        ),
      ],
    );
  }

  Widget _buildSafetyTipCard(ColorScheme colorScheme, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.teal.shade700, Colors.teal.shade500],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_rounded, color: Colors.white, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              l10n.safetyTip,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
