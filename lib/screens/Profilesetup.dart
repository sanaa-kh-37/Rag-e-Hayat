import 'package:flutter/material.dart';
import 'package:ragehayat/data/app_state.dart';
import 'package:ragehayat/data/models.dart';
import 'package:ragehayat/utils/format.dart';
import 'package:ragehayat/utils/launch_helper.dart';

class Profilesetup extends StatefulWidget {
  const Profilesetup({super.key});

  @override
  State<Profilesetup> createState() => _ProfilesetupState();
}

class _ProfilesetupState extends State<Profilesetup> {
  static const _red = Color(0xFFBB2B29);
  static const _dark = Color(0xFF530404);
  static const _muted = Color(0xFF774849);
  static const _border = Color(0xFFECA0A0);

  final TextEditingController _name = TextEditingController();
  final TextEditingController _area = TextEditingController();
  bool _loaded = false;

  String _gender = 'Woman';
  String _bloodGroup = 'B+';
  DateTime _dob = DateTime(1998, 5, 14);
  DateTime _lastDonation = DateTime(2026, 9, 12);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Fill the form once with the saved profile
    if (_loaded) return;
    _loaded = true;
    final profile = AppScope.read(context).profile;
    _name.text = profile.name;
    _area.text = profile.area;
    _gender = profile.gender;
    _bloodGroup = profile.bloodGroup;
    _dob = profile.dateOfBirth;
    _lastDonation = profile.lastDonation;
  }

  /// Saves the form. Returns false if a required field is empty.
  bool _saveProfile() {
    final name = _name.text.trim();
    final area = _area.text.trim();
    if (name.isEmpty || area.isEmpty) {
      showMessage(context, 'Enter your full name and area.');
      return false;
    }
    AppScope.read(context).saveProfile(UserProfile(
      name: name,
      area: area,
      gender: _gender,
      bloodGroup: _bloodGroup,
      dateOfBirth: _dob,
      lastDonation: _lastDonation,
    ));
    return true;
  }

  @override
  void dispose() {
    _name.dispose();
    _area.dispose();
    super.dispose();
  }

  // Shared box style for every field
  BoxDecoration get _boxDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: _border),
  );

  Widget _label(String text) => Text(
    text,
    style: const TextStyle(
      color: _muted,
      fontSize: 11,
      fontWeight: FontWeight.w600,
    ),
  );

  Widget _textField(String label, TextEditingController controller) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: _boxDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(label),
          TextField(
            controller: controller,
            style: const TextStyle(
              color: _dark,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            decoration: const InputDecoration(
              isDense: true,
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tapField(String label, String value, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: _boxDecoration,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label(label),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      color: _dark,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, color: _red, size: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _pickOption(
      String title, List<String> options, ValueChanged<String> onPicked) async {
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
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                title,
                style: const TextStyle(
                  color: _dark,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final o in options)
                    ListTile(
                      title: Text(o, style: const TextStyle(color: _dark)),
                      onTap: () => Navigator.pop(context, o),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (result != null) onPicked(result);
  }

  Future<void> _pickDate(DateTime initial, DateTime first, DateTime last,
      ValueChanged<DateTime> onPicked) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null) onPicked(picked);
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
                    'Profile setup',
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
                      'YOUR PROFILE',
                      style: TextStyle(
                        color: _red,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tell us about you',
                      style: TextStyle(
                        color: _dark,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Use one profile to donate and request blood.',
                      style: TextStyle(color: _muted, fontSize: 14),
                    ),
                    const SizedBox(height: 16),

                    _textField('Full name', _name),
                    const SizedBox(height: 8),

                    // Gender + Date of birth side by side
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _tapField(
                            'Gender',
                            _gender,
                                () => _pickOption(
                              'Select gender',
                              ['Woman', 'Man', 'Other'],
                                  (v) => setState(() => _gender = v),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _tapField(
                            'Date of birth',
                            formatDate(_dob),
                                () => _pickDate(
                              _dob,
                              DateTime(1940),
                              DateTime.now(),
                                  (d) => setState(() => _dob = d),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    _tapField(
                      'Blood group',
                      _bloodGroup,
                          () => _pickOption(
                        'Select blood group',
                        ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
                            (v) => setState(() => _bloodGroup = v),
                      ),
                    ),
                    const SizedBox(height: 8),

                    _textField('Area', _area),
                    const SizedBox(height: 8),

                    _tapField(
                      'Last donation',
                      formatDate(_lastDonation),
                          () => _pickDate(
                        _lastDonation,
                        DateTime(2000),
                        DateTime.now(),
                            (d) => setState(() => _lastDonation = d),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Use your last donation date if you know it.',
                      style: TextStyle(color: _muted, fontSize: 12),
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
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    if (_saveProfile()) {
                      Navigator.pushNamed(context, '/permissions');
                    }
                  },
                  child: const Text(
                    'Save and continue',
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
