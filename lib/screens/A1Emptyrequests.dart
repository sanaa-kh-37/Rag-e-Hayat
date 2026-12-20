import 'package:flutter/material.dart';
import 'package:ragehayat/widgets/app_bottom_nav.dart';

class A1Emptyrequests extends StatefulWidget {
  const A1Emptyrequests({super.key});

  @override
  State<A1Emptyrequests> createState() => _A1EmptyrequestsState();
}

class _A1EmptyrequestsState extends State<A1Emptyrequests> {
  static const _red = Color(0xFFBB2B29);
  static const _dark = Color(0xFF530404);
  static const _muted = Color(0xFF774849);
  static const _border = Color(0xFFECA0A0);
  static const _soft = Color(0xFFFFE8E8);

  static const _tabs = ['Active', 'Completed', 'Closed'];
  int _tab = 1; // Completed is selected in the design

  Widget _tabButton(int index) {
    final selected = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/myrequests');
          } else {
            setState(() => _tab = index);
          }
        },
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

  @override
  Widget build(BuildContext context) {
    final name = _tabs[_tab].toLowerCase();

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
                  children: [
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

                    // Illustration card
                    Container(
                      width: double.infinity,
                      height: 176,
                      decoration: BoxDecoration(
                        color: _soft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        // Replace with Image.asset('assets/images/empty.png')
                        child: Icon(Icons.inbox_outlined, color: _red, size: 80),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'MY REQUESTS',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _red,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'No $name requests yet',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _dark,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_tabs[_tab]} requests will appear here.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: _muted, fontSize: 14),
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
                        onPressed: () => Navigator.pushReplacementNamed(
                            context, '/myrequests'),
                        child: const Text(
                          'View active requests',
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