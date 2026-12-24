import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ragehayat/data/app_state.dart';
import 'package:ragehayat/data/models.dart';
import 'package:ragehayat/utils/format.dart';
import 'package:ragehayat/utils/launch_helper.dart';
import 'package:ragehayat/utils/run_task.dart';
import 'package:ragehayat/utils/validators.dart';
import 'package:ragehayat/widgets/option_sheet.dart';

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
  final TextEditingController _phone = TextEditingController();
  bool _loaded = false;

  String _gender = '';
  String _bloodGroup = '';
  DateTime? _dob;
  DateTime? _lastDonation; // null if they have never donated

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Fill the form once with the saved profile
    if (_loaded) return;
    _loaded = true;
    final profile = AppScope.read(context).profile;
    _name.text = profile.name;
    _area.text = profile.area;
    _phone.text = profile.phone;
    _gender = profile.gender;
    _bloodGroup = profile.bloodGroup;
    _dob = profile.dateOfBirth;
    _lastDonation = profile.lastDonation;
  }

  /// The first problem in the form, or null if everything is filled in.
  String? _findProblem() {
    if (_name.text.trim().isEmpty) return 'Enter your full name.';
    if (!isValidMobile(_phone.text)) {
      return 'Enter a 10-digit mobile number starting with 3.';
    }
    if (_gender.isEmpty) return 'Select your gender.';
    if (_dob == null) return 'Select your date of birth.';
    if (_bloodGroup.isEmpty) return 'Select your blood group.';
    if (_area.text.trim().isEmpty) return 'Enter your area.';
    return null;
  }

  /// Saves the form to Firestore. Returns false if it couldn't be saved.
  Future<bool> _saveProfile() async {
    final problem = _findProblem();
    if (problem != null) {
      showMessage(context, problem);
      return false;
    }
    final app = AppScope.read(context);
    return runTask(
      context,
          () => app.saveProfile(UserProfile(
        name: _name.text.trim(),
        phone: _phone.text,
        area: _area.text.trim(),
        gender: _gender,
        bloodGroup: _bloodGroup,
        dateOfBirth: _dob,
        lastDonation: _lastDonation,
      )),
    );
  }

  Future<void> _pickLastDonation() async {
    const never = 'I have never donated';
    const choose = 'Choose a date';
    final choice = await showOptionSheet(
      context,
      title: 'Last donation',
      options: const [never, choose],
      selected: _lastDonation == null ? never : choose,
    );
    if (choice == null || !mounted) return;
    if (choice == never) {
      setState(() => _lastDonation = null);
      return;
    }
    await _pickDate(
      _lastDonation ?? DateTime.now(),
      DateTime(2000),
      DateTime.now(),
          (d) => setState(() => _lastDonation = d),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _area.dispose();
    _phone.dispose();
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

  Widget _textField(String label, TextEditingController controller,
      {bool isPhone = false}) {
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
            keyboardType: isPhone ? TextInputType.phone : null,
            inputFormatters: isPhone
                ? [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ]
                : null,
            style: const TextStyle(
              color: _dark,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              prefixText: isPhone ? '+92  ' : null,
              hintText: isPhone ? '300 000 0000' : null,
              hintStyle: const TextStyle(color: _border),
              isDense: true,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 6),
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
                    tooltip: 'Log out',
                    icon: const Icon(Icons.arrow_back, color: _dark),
                    onPressed: () => logOut(context),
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

                    _textField('Mobile number', _phone, isPhone: true),
                    const SizedBox(height: 8),

                    // Gender + Date of birth side by side
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _tapField(
                            'Gender',
                            _gender.isEmpty ? 'Select' : _gender,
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
                            _dob == null ? 'Select' : formatDate(_dob!),
                                () => _pickDate(
                              _dob ?? DateTime(2000),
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
                      _bloodGroup.isEmpty ? 'Select' : _bloodGroup,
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
                      _lastDonation == null
                          ? 'Never donated'
                          : formatDate(_lastDonation!),
                      _pickLastDonation,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Leave this as Never donated if it’s your first time.',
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
                  onPressed: () async {
                    final saved = await _saveProfile();
                    if (saved && context.mounted) {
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
