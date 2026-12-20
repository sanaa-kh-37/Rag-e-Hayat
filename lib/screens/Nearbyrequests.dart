import 'package:flutter/material.dart';
import 'package:ragehayat/widgets/app_bottom_nav.dart';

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

  static const _filters = ['All', 'B+', 'Urgent'];
  int _filter = 0;

  // (blood group, hospital, details, isUrgent)
  static const _requests = [
    ('B+', 'Ayub Teaching Hospital', '2 units  ·  2.4 km  ·  Urgent', true),
    ('O+', 'District Headquarters Hospital', '1 unit  ·  3.7 km  ·  Today', false),
    ('A−', 'Combined Military Hospital', '2 units  ·  4.1 km  ·  Tomorrow', false),
  ];

  List<(String, String, String, bool)> get _visible {
    switch (_filter) {
      case 1:
        return _requests.where((r) => r.$1 == 'B+').toList();
      case 2:
        return _requests.where((r) => r.$4).toList();
      default:
        return _requests.toList();
    }
  }

  Widget _chip(int index) {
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
            _filters[index],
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

  Widget _requestCard(String group, String hospital, String details) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/requestdetails'),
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
                group,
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
                    hospital,
                    style: const TextStyle(
                      color: _dark,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    details,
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
    final items = _visible;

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
                    onPressed: () {},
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
                        _chip(0),
                        const SizedBox(width: 8),
                        _chip(1),
                        const SizedBox(width: 8),
                        _chip(2),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Request cards
                    for (final r in items) ...[
                      _requestCard(r.$1, r.$2, r.$3),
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