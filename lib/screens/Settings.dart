import 'package:flutter/material.dart';
import 'package:ragehayat/data/app_state.dart';
import 'package:ragehayat/widgets/option_sheet.dart';
import 'package:ragehayat/data/auth_service.dart';
import 'package:ragehayat/utils/run_task.dart';
import 'package:ragehayat/widgets/password_dialog.dart';

class Settings extends StatelessWidget {
  const Settings({super.key});

  static const _red = Color(0xFFBB2B29);
  static const _dark = Color(0xFF530404);
  static const _muted = Color(0xFF774849);
  static const _border = Color(0xFFECA0A0);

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

  Future<void> _pickLanguage(BuildContext context) async {
    final app = AppScope.read(context);
    final result = await showOptionSheet(
      context,
      title: 'Choose your language',
      options: const ['English', 'Urdu', 'Roman Urdu'],
      selected: app.language,
    );
    if (result == null || !context.mounted) return;
    await runTask(context, () => app.setLanguage(result));
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final app = AppScope.read(context);
    final password = await showDialog<String>(
      context: context,
      builder: (_) => const PasswordDialog(),
    );
    if (password == null || !context.mounted) return;

    final done = await runTask(context, () async {
      await AuthService.confirmPassword(password);
      await app.deleteAccount();
      await AuthService.deleteLogin();
    });
    if (!done || !context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/language', (r) => false);
    app.clear();
  }

  void _openAlertPreferences(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFFFF9F9),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        final app = AppScope.of(sheetContext);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Alert preferences',
                  style: TextStyle(
                    color: _dark,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                _switchRow(
                  icon: Icons.notifications_outlined,
                  title: 'Request alerts',
                  subtitle: 'Matching requests and updates on yours',
                  value: app.requestAlerts,
                  onChanged: (v) =>
                      runTask(sheetContext, () => app.setRequestAlerts(v)),
                ),
                const SizedBox(height: 16),
                _switchRow(
                  icon: Icons.water_drop_outlined,
                  title: 'Donation alerts',
                  subtitle: 'Cooldown and badge updates',
                  value: app.donationAlerts,
                  onChanged: (v) =>
                      runTask(sheetContext, () => app.setDonationAlerts(v)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _switchRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: _cardDecoration,
      child: Row(
        children: [
          Icon(icon, color: _red, size: 24),
          const SizedBox(width: 12),
          Expanded(child: _titleSubtitle(title, subtitle)),
          Switch(
            value: value,
            activeColor: Colors.white,
            activeTrackColor: _red,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: _border,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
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
                      subtitle: app.language,
                      onTap: () => _pickLanguage(context),
                    ),
                    const SizedBox(height: 16),

                    _switchRow(
                      icon: Icons.favorite_outline,
                      title: 'Donor availability',
                      subtitle: app.available
                          ? 'Matching alerts are on'
                          : 'Matching alerts are off',
                      value: app.available,
                      onChanged: (v) =>
                          runTask(context, () => app.setAvailable(v)),
                    ),
                    const SizedBox(height: 16),

                    _switchRow(
                      icon: Icons.location_on_outlined,
                      title: 'Location access',
                      subtitle: app.locationAllowed
                          ? 'Approximate location allowed'
                          : 'Location is off',
                      value: app.locationAllowed,
                      onChanged: (v) =>
                          runTask(context, () => app.setLocationAllowed(v)),
                    ),
                    const SizedBox(height: 16),

                    _row(
                      icon: Icons.notifications_outlined,
                      title: 'Alert preferences',
                      subtitle: 'Request and donation alerts',
                      onTap: () => _openAlertPreferences(context),
                    ),
                    const SizedBox(height: 16),

                    _row(
                      icon: Icons.wifi_off_outlined,
                      title: 'Offline preview',
                      subtitle: 'See the prototype’s connection state',
                      onTap: () => Navigator.pushNamed(context, '/nointernet'),
                    ),
                    const SizedBox(height: 16),

                    _row(
                      icon: Icons.logout,
                      title: 'Log out',
                      subtitle: AuthService.email ?? '',
                      onTap: () => logOut(context),
                    ),
                    const SizedBox(height: 16),

                    _row(
                      icon: Icons.delete_outline,
                      title: 'Delete account',
                      subtitle: 'Removes your profile, requests and donations',
                      onTap: () => _deleteAccount(context),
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
