import 'package:flutter/material.dart';

class BWelcome extends StatelessWidget {
  const BWelcome({super.key});

  static const _red = Color(0xFFBB2B29);
  static const _dark = Color(0xFF530404);
  static const _muted = Color(0xFF774849);
  static const _border = Color(0xFFECA0A0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F9),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Illustration card
                    Container(
                      width: double.infinity,
                      height: 208,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE8E8),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        // Replace with your image:
                        // Image.asset('assets/images/welcome2.png', height: 152)
                        child: Icon(Icons.location_on, color: _red, size: 96),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'WELCOME  /  02 OF 03',
                      style: TextStyle(
                        color: _red,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Reach donors nearby.',
                      style: TextStyle(
                        color: _dark,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Request blood and follow updates as the search expands to nearby areas.',
                      style: TextStyle(color: _muted, fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    // Page dots: second one is active
                    Row(
                      children: [
                        _dot(),
                        const SizedBox(width: 8),
                        Container(
                          width: 32,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _red,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _dot(),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      style: _outlined(),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Back', style: _btnText),
                    ),
                  ),
                  const SizedBox(height: 8),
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
                          Navigator.pushNamed(context, '/welcomec'),
                      child: const Text('Next', style: _btnText),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      style: _outlined(),
                      onPressed: () => Navigator.pushNamed(context, '/login'),
                      child: const Text('Skip', style: _btnText),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _btnText = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);

  static ButtonStyle _outlined() => OutlinedButton.styleFrom(
    backgroundColor: Colors.white,
    foregroundColor: _red,
    side: const BorderSide(color: _border),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  );

  static Widget _dot() => Container(
    width: 8,
    height: 8,
    decoration: BoxDecoration(
      color: _border,
      borderRadius: BorderRadius.circular(4),
    ),
  );
}