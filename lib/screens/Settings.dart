import 'package:flutter/material.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  static const _red = Color(0xFFBB2B29);
  static const _dark = Color(0xFF530404);
  static const _muted = Color(0xFF774849);
  static const _border = Color(0xFFECA0A0);

  String _language = 'English';
  bool _available = true;

  BoxDecoration get _cardDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: _border),
  );

  Widget _titleSubtitle(String title, String subtitle) {
    return Column(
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
    );
  }

  Widget _row({
    IconData? icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: _cardDecoration,
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: _red, size: 24),
              const SizedBox(width: 12),
            ],
            Expanded(child: _titleSubtitle(title, subtitle)),
            const Icon(Icons.chevron_right, color: _red),
          ],
        ),
      ),
    );
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _pickLanguage() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFFFFF9F9),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Choose your language',
                style: TextStyle(
                  color: _dark,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (final o in ['English', 'Urdu', 'Roman Urdu'])
              ListTile(
                title: Text(o, style: const TextStyle(color: _dark)),
                trailing: o == _language
                    ? const Icon(Icons.check_circle, color: _red)
                    : null,
                onTap: () => Navigator.pop(context, o),
              ),
          ],
        ),
      ),
    );
    if (result != null) setState(() => _language = result);
  }

  @override
  Widget build(BuildContext context) {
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
                    'Settings',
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
                    const Text(
                      'PREFERENCES',
                      style: TextStyle(
                        color: _red,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Settings',
                      style: TextStyle(
                        color: _dark,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Manage how Rag-e-Hayat works for you.',
                      style: TextStyle(color: _muted, fontSize: 14),
                    ),
                    const SizedBox(height: 16),

                    // Language
                    _row(
                      title: 'Language',
                      subtitle: _language,
                      onTap: _pickLanguage,
                    ),
                    const SizedBox(height: 16),

                    // Donor availability (switch)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: _cardDecoration,
                      child: Row(
                        children: [
                          const Icon(Icons.favorite_outline,
                              color: _red, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _titleSubtitle(
                              'Donor availability',
                              _available
                                  ? 'Matching alerts are on'
                                  : 'Matching alerts are off',
                            ),
                          ),
                          Switch(
                            value: _available,
                            activeColor: Colors.white,
                            activeTrackColor: _red,
                            inactiveThumbColor: Colors.white,
                            inactiveTrackColor: _border,
                            onChanged: (v) => setState(() => _available = v),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    _row(
                      icon: Icons.location_on_outlined,
                      title: 'Location access',
                      subtitle: 'Approximate location allowed',
                      onTap: () => _snack('Location settings open here'),
                    ),
                    const SizedBox(height: 16),

                    _row(
                      icon: Icons.notifications_outlined,
                      title: 'Alert preferences',
                      subtitle: 'Request and donation alerts',
                      onTap: () => _snack('Alert preferences open here'),
                    ),
                    const SizedBox(height: 16),

                    _row(
                      icon: Icons.wifi_off_outlined,
                      title: 'Offline preview',
                      subtitle: 'See the prototype’s connection state',
                      onTap: () => Navigator.pushNamed(context, '/nointernet'),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: SizedBox(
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
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Back to profile',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}