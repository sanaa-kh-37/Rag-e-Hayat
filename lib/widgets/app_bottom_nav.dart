import 'package:flutter/material.dart';

class AppBottomNav extends StatelessWidget {
  /// 0 = Home, 1 = Requests, 2 = Donate, 3 = Profile
  final int currentIndex;

  const AppBottomNav({super.key, required this.currentIndex});

  static const _red = Color(0xFFBB2B29);
  static const _muted = Color(0xFF774849);
  static const _border = Color(0xFFECA0A0);

  static const _routes = [
    '/home',
    '/myrequests',
    '/nearbyrequests',
    '/profile',
  ];

  static const _items = [
    (Icons.home_outlined, Icons.home, 'Home'),
    (Icons.description_outlined, Icons.description, 'Requests'),
    (Icons.water_drop_outlined, Icons.water_drop, 'Donate'),
    (Icons.person_outline, Icons.person, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      decoration: const BoxDecoration(
        color: Color(0xFFFFF9F9),
        border: Border(top: BorderSide(color: _border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (int i = 0; i < 4; i++)
              Expanded(
                child: InkWell(
                  onTap: () {
                    if (i == currentIndex) return;
                    Navigator.pushReplacementNamed(context, _routes[i]);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: i == currentIndex
                              ? const Color(0xFFFFE8E8)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          i == currentIndex ? _items[i].$2 : _items[i].$1,
                          size: 22,
                          color: i == currentIndex ? _red : _muted,
                        ),
                      ),
                      Text(
                        _items[i].$3,
                        style: TextStyle(
                          color: i == currentIndex ? _red : _muted,
                          fontSize: 10,
                          fontWeight: i == currentIndex
                              ? FontWeight.w600
                              : FontWeight.w500,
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