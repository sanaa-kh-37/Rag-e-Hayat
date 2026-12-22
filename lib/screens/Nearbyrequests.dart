import 'package:flutter/material.dart';
import 'package:ragehayat/widgets/app_bottom_nav.dart';
import 'package:ragehayat/data/app_state.dart';
import 'package:ragehayat/data/models.dart';
import 'package:ragehayat/utils/format.dart';
import 'package:ragehayat/widgets/option_sheet.dart';

class Nearbyrequests extends StatefulWidget {
  const Nearbyrequests({super.key});

  @override
  State<Nearbyrequests> createState() => _NearbyrequestsState();
}

class _NearbyrequestsState extends State<Nearbyrequests> {
  static const _red = Color(0xFFBB2B29);
  static const _dark = Color(0xFF530404);
  static const _muted = Color(0xFF774849);
  static const _border = Color(0xFFECA0A0);
  static const _soft = Color(0xFFFFE8E8);

  static const _distances = {
    'Any distance': double.infinity,
    'Within 3 km': 3.0,
    'Within 4 km': 4.0,
    'Within 7 km': 7.0,
  };

  int _filter = 0;
  String _distance = 'Any distance';

  /// All, the user's own blood group, or urgent only.
  List<String> _filters(AppState app) =>
      ['All', app.profile.bloodGroup, 'Urgent'];

  List<BloodRequest> _visible(AppState app) {
    final maxKm = _distances[_distance]!;
    return app.nearbyRequests.where((r) {
      if (r.hospital.distanceKm > maxKm) return false;
      if (_filter == 1) return r.bloodGroup == app.profile.bloodGroup;
      if (_filter == 2) return r.isUrgent;
      return true;
    }).toList();
  }

  Future<void> _openFilter() async {
    final result = await showOptionSheet(
      context,
      title: 'Filter by distance',
      options: _distances.keys.toList(),
      selected: _distance,
    );
    if (result != null) setState(() => _distance = result);
  }

  String _details(BloodRequest r) {
    final when = r.isUrgent ? r.urgency : formatDay(r.neededBy);
    final accepted =
    r.reply == DonorReply.accepted ? '  ·  You accepted' : '';
    return '${formatUnits(r.units)}  ·  ${r.hospital.distanceKm} km  ·  $when$accepted';
  }

  Widget _chip(int index, String label) {
    final selected = _filter == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _filter = index),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? _red : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: selected ? null : Border.all(color: _border),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : _red,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _requestCard(BloodRequest request) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        '/requestdetails',
        arguments: request,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _soft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              decoration: BoxDecoration(
                color: _border,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                request.bloodGroup,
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
                    request.hospital.name,
                    style: const TextStyle(
                      color: _dark,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    _details(request),
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: _red, size: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final items = _visible(app);
    final filters = _filters(app);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F9),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      body: SafeArea(
        child: Column(
          children: [
            // Top bar (main tab: no back arrow)
            Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Nearby requests',
                      style: TextStyle(
                        color: _dark,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.filter_list, color: _red),
                    tooltip: 'Filter',
                    onPressed: _openFilter,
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
                    const Text(
                      'ABBOTTABAD AREA',
                      style: TextStyle(
                        color: _red,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Nearby requests',
                      style: TextStyle(
                        color: _dark,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'See requests you can respond to.',
                      style: TextStyle(color: _muted, fontSize: 14),
                    ),
                    const SizedBox(height: 16),

                    // Filter chips
                    Row(
                      children: [
                        _chip(0, filters[0]),
                        const SizedBox(width: 8),
                        _chip(1, filters[1]),
                        const SizedBox(width: 8),
                        _chip(2, filters[2]),
                      ],
                    ),
                    const SizedBox(height: 16),

                    if (_distance != 'Any distance') ...[
                      Text(
                        'Filter: $_distance',
                        style: const TextStyle(color: _muted, fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                    ],

                    // Request cards
                    for (final r in items) ...[
                      _requestCard(r),
                      const SizedBox(height: 16),
                    ],
                    if (items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 16),
                        child: Center(
                          child: Text(
                            'No requests match this filter.',
                            style: TextStyle(color: _muted, fontSize: 14),
                          ),
                        ),
                      ),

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
                        child: const Row(
                          children: [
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
                                    'Check your readiness before donating.',
                                    style: TextStyle(
                                        color: _muted, fontSize: 11),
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
