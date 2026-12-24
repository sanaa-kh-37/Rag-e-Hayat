import 'package:flutter/material.dart';
import 'package:ragehayat/widgets/app_bottom_nav.dart';
import 'package:ragehayat/data/app_state.dart';
import 'package:ragehayat/data/models.dart';
import 'package:ragehayat/utils/format.dart';
import 'package:ragehayat/widgets/option_sheet.dart';

class Myrequests extends StatefulWidget {
  const Myrequests({super.key});

  @override
  State<Myrequests> createState() => _MyrequestsState();
}

class _MyrequestsState extends State<Myrequests> {
  static const _red = Color(0xFFBB2B29);
  static const _dark = Color(0xFF530404);
  static const _muted = Color(0xFF774849);
  static const _border = Color(0xFFECA0A0);
  static const _soft = Color(0xFFFFE8E8);

  static const _tabs = ['Active', 'Completed', 'Closed'];
  int _tab = 0;
  String _urgency = 'All';

  Future<void> _openFilter() async {
    final result = await showOptionSheet(
      context,
      title: 'Filter by urgency',
      options: const ['All', 'Critical', 'Urgent', 'Normal'],
      selected: _urgency,
    );
    if (result != null) setState(() => _urgency = result);
  }

  Widget _tabButton(int index) {
    final selected = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? _red : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: selected ? null : Border.all(color: _border),
          ),
          child: Text(
            _tabs[index],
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
        '/requesttracking',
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
                    '${request.code}  ·  ${formatUnits(request.units)}  ·  ${request.status.label}',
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
    final status = RequestStatus.values[_tab];
    final items = app.myRequests
        .where((r) =>
    r.status == status && (_urgency == 'All' || r.urgency == _urgency))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F9),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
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
                      'My requests',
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
                      'YOUR REQUESTS',
                      style: TextStyle(
                        color: _red,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'My requests',
                      style: TextStyle(
                        color: _dark,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Follow the blood requests you’ve submitted.',
                      style: TextStyle(color: _muted, fontSize: 14),
                    ),
                    const SizedBox(height: 16),

                    // Tabs
                    Row(
                      children: [
                        _tabButton(0),
                        const SizedBox(width: 8),
                        _tabButton(1),
                        const SizedBox(width: 8),
                        _tabButton(2),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Tab content
                    if (_urgency != 'All') ...[
                      Text(
                        'Filter: $_urgency',
                        style: const TextStyle(color: _muted, fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                    ],
                    for (int i = 0; i < items.length; i++) ...[
                      if (i > 0) const SizedBox(height: 16),
                      _requestCard(items[i]),
                    ],
                    if (items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: Text(
                            _urgency == 'All'
                                ? 'No ${_tabs[_tab].toLowerCase()} requests here.'
                                : 'No ${_tabs[_tab].toLowerCase()} requests match this filter.',
                            style:
                            const TextStyle(color: _muted, fontSize: 14),
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: _red,
                          side: const BorderSide(color: _border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () =>
                            Navigator.pushNamed(context, '/createrequest'),
                        child: const Text(
                          'Create a request',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600),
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
