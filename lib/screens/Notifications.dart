import 'package:flutter/material.dart';
import 'package:ragehayat/data/app_state.dart';
import 'package:ragehayat/utils/format.dart';

class Notifications extends StatelessWidget {
  const Notifications({super.key});

  static const _red = Color(0xFFBB2B29);
  static const _dark = Color(0xFF530404);
  static const _muted = Color(0xFF774849);
  static const _border = Color(0xFFECA0A0);

  Widget _sectionLabel(String text) => Text(
    text,
    style: const TextStyle(
      color: _red,
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.25,
    ),
  );

  Widget _item(BuildContext context, IconData icon, String title,
      String subtitle, String route, {Object? arguments}) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route, arguments: arguments),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border),
        ),
        child: Row(
          children: [
            Icon(icon, color: _red, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: _dark,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(color: _muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: _red),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final match =
    app.available && app.requestAlerts ? app.matchingRequest : null;
    final accepted = app.myRequests
        .where((r) => r.isActive && r.donors.isNotEmpty)
        .toList();
    final badgeName =
    app.donations.length >= 2 ? 'Repeat donor' : 'First donation';
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F9),
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: _dark),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Notifications',
                    style: TextStyle(
                      color: _dark,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionLabel('ACTIVITY'),
                    const SizedBox(height: 4),
                    const Text(
                      'Notifications',
                      style: TextStyle(
                        color: _dark,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Blood requests and updates in one place.',
                      style: TextStyle(color: _muted, fontSize: 14),
                    ),
                    const SizedBox(height: 16),

                    _sectionLabel('TODAY'),
                    const SizedBox(height: 16),
                    if (match != null) ...[
                      _item(
                        context,
                        Icons.notifications_active_outlined,
                        '${match.bloodGroup} request nearby',
                        '${match.hospital.name}  ·  ${match.hospital.distanceKm} km  ·  ${match.urgency}',
                        '/incomingalert',
                        arguments: match,
                      ),
                      const SizedBox(height: 16),
                    ],
                    for (final r in accepted) ...[
                      _item(
                        context,
                        Icons.check_circle_outline,
                        r.donors.length == 1
                            ? 'One donor accepted'
                            : '${r.donors.length} donors accepted',
                        'Your ${r.bloodGroup} request ${r.code}',
                        '/requesttracking',
                        arguments: r,
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (match == null && accepted.isEmpty) ...[
                      const Text(
                        'Nothing new right now.',
                        style: TextStyle(color: _muted, fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                    ],

                    if (app.donationAlerts && app.donations.isNotEmpty) ...[
                      _sectionLabel('EARLIER'),
                      const SizedBox(height: 16),
                      _item(
                        context,
                        Icons.emoji_events_outlined,
                        'Your donor badge is ready',
                        '$badgeName  ·  ${formatDate(app.donations.first.date)}',
                        '/badges',
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
