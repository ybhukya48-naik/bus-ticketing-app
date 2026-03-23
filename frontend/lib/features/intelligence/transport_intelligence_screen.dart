import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class TransportIntelligenceScreen extends StatelessWidget {
  const TransportIntelligenceScreen({super.key});

  static const List<_IntelligencePoint> _points = [
    _IntelligencePoint(
      title: 'Unified Passenger Timeline',
      concept: 'End-to-end trip state from booking to drop-off.',
      example: 'Example: Show Boarding Confirmed -> Bus Arrived -> Seat Settled in one flow.',
      accent: Color(0xFF1D4ED8),
      icon: Icons.timeline_outlined,
    ),
    _IntelligencePoint(
      title: 'Journey Assurance Score',
      concept: 'Confidence score using punctuality, incidents, and occupancy trends.',
      example: 'Example: Route score 88/100 with low delay risk and medium crowd level.',
      accent: Color(0xFF0F766E),
      icon: Icons.verified_outlined,
    ),
    _IntelligencePoint(
      title: 'Predictive Delay Engine',
      concept: 'Forecast delay before it happens using corridor history + traffic signals.',
      example: 'Example: Alert riders 17 minutes early that ETA is drifting by 8 minutes.',
      accent: Color(0xFFB45309),
      icon: Icons.schedule_send_outlined,
    ),
    _IntelligencePoint(
      title: 'Smart Seat Suggestion',
      concept: 'Seat recommendation based on boarding stage, comfort, and transfer priority.',
      example: 'Example: Suggest lower deck front-left for quick interchange at Secunderabad.',
      accent: Color(0xFF7C3AED),
      icon: Icons.event_seat_outlined,
    ),
    _IntelligencePoint(
      title: 'Dynamic Waitlist Recovery',
      concept: 'Auto-promote waitlisted users when cancellations happen near departure.',
      example: 'Example: WL-03 becomes Confirmed at T-22 mins with instant one-tap payment.',
      accent: Color(0xFF0E7490),
      icon: Icons.swap_vert_circle_outlined,
    ),
    _IntelligencePoint(
      title: 'Crowd Heatmap by Stop',
      concept: 'Stop-level load prediction to reduce chaotic boarding.',
      example: 'Example: Mark Ameerpet as High crowd at 8:45 AM and suggest alternate stop.',
      accent: Color(0xFFBE123C),
      icon: Icons.heat_pump_outlined,
    ),
    _IntelligencePoint(
      title: 'Incident + SOS Command Layer',
      concept: 'Passenger SOS, driver panic, and control-room escalation in one pipeline.',
      example: 'Example: SOS event opens live location, coach details, and nearest responder.',
      accent: Color(0xFFB91C1C),
      icon: Icons.sos_outlined,
    ),
    _IntelligencePoint(
      title: 'Family Safety Sync',
      concept: 'Share live journey status with trusted contacts.',
      example: 'Example: Parent gets live boarding + ETA milestones for student travel.',
      accent: Color(0xFF475569),
      icon: Icons.family_restroom_outlined,
    ),
    _IntelligencePoint(
      title: 'Multi-Modal Transfer Coach',
      concept: 'Suggest metro, feeder, or cab transfer based on arrival drift.',
      example: 'Example: Bus delay triggers alternate metro interchange suggestion automatically.',
      accent: Color(0xFF334155),
      icon: Icons.alt_route_outlined,
    ),
    _IntelligencePoint(
      title: 'Smart Refund + Trust Engine',
      concept: 'Policy-aware auto refunds for disruption events.',
      example: 'Example: 25+ minute route disruption triggers instant wallet credit.',
      accent: Color(0xFF166534),
      icon: Icons.account_balance_wallet_outlined,
    ),
    _IntelligencePoint(
      title: 'Operator Control Tower',
      concept: 'Fleet occupancy, incidents, and route health at a glance.',
      example: 'Example: Dispatcher reassigns backup bus when occupancy crosses threshold.',
      accent: Color(0xFF1E40AF),
      icon: Icons.space_dashboard_outlined,
    ),
    _IntelligencePoint(
      title: 'Parcel + Passenger Co-Optimization',
      concept: 'Balance parcel loads with passenger comfort and boarding time.',
      example: 'Example: Parcel slot closes automatically when aisle density rises.',
      accent: Color(0xFF92400E),
      icon: Icons.inventory_2_outlined,
    ),
    _IntelligencePoint(
      title: 'City-Scale Learning Loop',
      concept: 'Use daily trip outcomes to improve predictions every week.',
      example: 'Example: Friday corridor model retrained from past 30 days of movement data.',
      accent: Color(0xFF4338CA),
      icon: Icons.auto_graph_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transport Intelligence'),
      ),
      body: Stack(
        children: [
          const _AmbientBackground(),
          ListView(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
            children: [
              _HeroCard(pointsCount: _points.length),
              const SizedBox(height: 12),
              ..._points.asMap().entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _PointCard(
                        index: entry.key + 1,
                        point: entry.value,
                      ),
                    ),
                  ),
              const SizedBox(height: 8),
              const _KillerLineCard(),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.pointsCount});

  final int pointsCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B1B5C), Color(0xFF1E40AF)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x320F172A),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Top Strong Points',
            style: TextStyle(
              color: Color(0xE6FFFFFF),
              letterSpacing: 0.4,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'From booking app to mobility intelligence system',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              height: 1.2,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '$pointsCount strategic capabilities now mapped inside the product vision.',
            style: const TextStyle(
              color: Color(0xDBFFFFFF),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _PointCard extends StatelessWidget {
  const _PointCard({required this.index, required this.point});

  final int index;
  final _IntelligencePoint point;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE7FF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: point.accent.withAlpha(28),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    '$index',
                    style: TextStyle(
                      color: point.accent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    point.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Icon(point.icon, size: 18, color: point.accent),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              point.concept,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              point.example,
              style: const TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KillerLineCard extends StatelessWidget {
  const _KillerLineCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Text(
        'Killer line: We are not only digitizing bus booking, we are building a real-time transport intelligence layer for the city.',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          height: 1.3,
        ),
      ),
    );
  }
}

class _AmbientBackground extends StatelessWidget {
  const _AmbientBackground();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            left: -110,
            top: -100,
            child: Container(
              width: 260,
              height: 260,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x2B60A5FA), Color(0x0060A5FA)],
                ),
              ),
            ),
          ),
          Positioned(
            right: -80,
            top: 260,
            child: Container(
              width: 220,
              height: 220,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x1F0EA5E9), Color(0x000EA5E9)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IntelligencePoint {
  const _IntelligencePoint({
    required this.title,
    required this.concept,
    required this.example,
    required this.accent,
    required this.icon,
  });

  final String title;
  final String concept;
  final String example;
  final Color accent;
  final IconData icon;
}