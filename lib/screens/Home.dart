import 'package:flutter/material.dart';
import 'package:ragehayat/widgets/app_bottom_nav.dart';
import 'package:ragehayat/data/app_state.dart';
import 'package:ragehayat/data/models.dart';
import 'package:ragehayat/utils/format.dart';
import 'package:ragehayat/utils/run_task.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  static const _red = Color(0xFFBB2B29);
  static const _dark = Color(0xFF530404);
  static const _muted = Color(0xFF774849);
  static const _border = Color(0xFFECA0A0);
  static const _soft = Color(0xFFFFE8E8);

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final available = app.available;
    // The nearest request this donor can help with
    final BloodRequest? nearest = app.matchingRequest;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F9),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined, color: _red),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Abbottabad',
                      style: TextStyle(
                        color: _dark,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined,
                        color: _red),
                    onPressed: () =>
                        Navigator.pushNamed(context, '/notifications'),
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
                    Text(
                      formatHeaderDate(DateTime.now()),
                      style: const TextStyle(
                        color: _red,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Salam, ${app.profile.firstName}',
                      style: const TextStyle(
                        color: _dark,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Here’s what’s happening near you.',
                      style: TextStyle(color: _muted, fontSize: 14),
                    ),
                    const SizedBox(height: 12),

                    // Availability card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: _soft,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  available
                                      ? 'Available to help'
                                      : 'Not available',
                                  style: const TextStyle(
                                    color: _dark,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  available
                                      ? 'Matching alerts are on'
                                      : 'Matching alerts are off',
                                  style: const TextStyle(
                                      color: _muted, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: available,
                            activeColor: Colors.white,
                            activeTrackColor: _red,
                            inactiveThumbColor: Colors.white,
                            inactiveTrackColor: _border,
                            onChanged: (v) =>
                                runTask(context, () => app.setAvailable(v)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Cooldown card
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/cooldown'),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _border),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.access_time, color: _red, size: 24),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Donation cooldown',
                                    style: TextStyle(
                                      color: _dark,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    'Check your next eligibility date.',
                                    style: TextStyle(
                                        color: _muted, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right, color: _red),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Request blood button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _red,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () =>
                            Navigator.pushNamed(context, '/createrequest'),
                        child: const Text(
                          'Request blood',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Nearby requests header
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Nearby requests',
                            style: TextStyle(
                              color: _dark,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pushReplacementNamed(
                              context, '/nearbyrequests'),
                          child: const Text(
                            'See all  ›',
                            style: TextStyle(
                              color: _red,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Request card
                    if (nearest == null)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'No nearby requests match your blood group right now.',
                          style: TextStyle(color: _muted, fontSize: 14),
                        ),
                      )
                    else
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(
                            context, '/requestdetails',
                            arguments: nearest),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: _soft,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: _border),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 12),
                                decoration: BoxDecoration(
                                  color: _border,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  nearest.bloodGroup,
                                  style: const TextStyle(
                                    color: _dark,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      nearest.hospital.name,
                                      style: const TextStyle(
                                        color: _dark,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      '${formatUnits(nearest.units)}  ·  ${nearest.hospital.distanceKm} km  ·  ${nearest.urgency}',
                                      style: const TextStyle(
                                        color: _muted,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right,
                                  color: _red, size: 20),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),

                    // Community spotlight
                    GestureDetector(
                      onTap: () =>
                          Navigator.pushNamed(context, '/donorofthemonth'),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: _soft,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _border),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.emoji_events_outlined,
                                color: _red, size: 24),
                            SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'COMMUNITY SPOTLIGHT',
                                    style: TextStyle(
                                      color: _red,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Meet December’s featured donor',
                                    style: TextStyle(
                                      color: _dark,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right, color: _red),
                          ],
                        ),
                      ),
                    ),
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
