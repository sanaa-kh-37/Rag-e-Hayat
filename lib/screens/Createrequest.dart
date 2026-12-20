import 'package:flutter/material.dart';

class Createrequest extends StatefulWidget {
  const Createrequest({super.key});

  @override
  State<Createrequest> createState() => _CreaterequestState();
}

class _CreaterequestState extends State<Createrequest> {
  static const _red = Color(0xFFBB2B29);
  static const _dark = Color(0xFF530404);
  static const _muted = Color(0xFF774849);
  static const _border = Color(0xFFECA0A0);

  final TextEditingController _patient = TextEditingController(text: 'Sara K.');
  final TextEditingController _note =
  TextEditingController(text: 'Contact the blood bank on arrival.');

  String _bloodGroup = 'O+';
  String _units = '2 units';
  String _hospital = 'Ayub Teaching Hospital';
  String _urgency = 'Urgent';
  DateTime _neededBy = DateTime.now().copyWith(hour: 18, minute: 0);
  bool _confirmed = false;

  @override
  void dispose() {
    _patient.dispose();
    _note.dispose();
    super.dispose();
  }

  String _fmtNeededBy() {
    final now = DateTime.now();
    final isToday = _neededBy.year == now.year &&
        _neededBy.month == now.month &&
        _neededBy.day == now.day;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final h = _neededBy.hour % 12 == 0 ? 12 : _neededBy.hour % 12;
    final m = _neededBy.minute.toString().padLeft(2, '0');
    final ampm = _neededBy.hour >= 12 ? 'PM' : 'AM';
    final day = isToday
        ? 'Today'
        : '${_neededBy.day} ${months[_neededBy.month - 1]}';
    return '$day, $h:$m $ampm';
  }

  BoxDecoration get _box => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: _border),
  );

  Widget _label(String t) => Text(
    t,
    style: const TextStyle(
        color: _muted, fontSize: 11, fontWeight: FontWeight.w600),
  );

  Widget _textField(String label, TextEditingController c) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: _box,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(label),
          TextField(
            controller: c,
            style: const TextStyle(
                color: _dark, fontSize: 14, fontWeight: FontWeight.w500),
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
        decoration: _box,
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: _dark,
                        fontSize: 14,
                        fontWeight: FontWeight.w500),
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
              child: Text(title,
                  style: const TextStyle(
                      color: _dark,
                      fontSize: 18,
                      fontWeight: FontWeight.w600)),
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

  Future<void> _pickHospital() async {
    final result = await Navigator.pushNamed(context, '/hospitalselector');
    if (result is String) setState(() => _hospital = result);
  }

  Future<void> _pickNeededBy() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _neededBy.isBefore(now) ? now : _neededBy,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_neededBy),
    );
    if (time == null) return;
    setState(() {
      _neededBy =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  void _submit() {
    if (!_confirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please confirm the request details are accurate.')),
      );
      return;
    }
    Navigator.pushNamed(context, '/requestsubmitted');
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
                    'Request blood',
                    style: TextStyle(
                        color: _dark,
                        fontSize: 18,
                        fontWeight: FontWeight.w600),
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
                      'NEW REQUEST  /  ABBOTTABAD',
                      style: TextStyle(
                        color: _red,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.25,
                      ),
                    ),
                    const SizedBox(height: 8),

                    _textField('Patient name', _patient),
                    const SizedBox(height: 8),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _tapField(
                            'Blood group',
                            _bloodGroup,
                                () => _pickOption(
                              'Select blood group',
                              ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
                                  (v) => setState(() => _bloodGroup = v),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _tapField(
                            'Units needed',
                            _units,
                                () => _pickOption(
                              'Units needed',
                              [
                                '1 unit',
                                '2 units',
                                '3 units',
                                '4 units',
                                '5 units',
                                '6 units'
                              ],
                                  (v) => setState(() => _units = v),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    _tapField('Hospital', _hospital, _pickHospital),
                    const SizedBox(height: 8),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _tapField(
                            'Urgency',
                            _urgency,
                                () => _pickOption(
                              'Urgency',
                              ['Critical', 'Urgent', 'Normal'],
                                  (v) => setState(() => _urgency = v),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _tapField(
                              'Needed by', _fmtNeededBy(), _pickNeededBy),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    _textField('Note', _note),
                    const SizedBox(height: 8),

                    // Confirm checkbox
                    InkWell(
                      onTap: () => setState(() => _confirmed = !_confirmed),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Row(
                          children: [
                            Checkbox(
                              value: _confirmed,
                              activeColor: _red,
                              side: const BorderSide(color: _red, width: 1.5),
                              onChanged: (v) =>
                                  setState(() => _confirmed = v ?? false),
                            ),
                            const Expanded(
                              child: Text(
                                'I confirm the request details are accurate.',
                                style: TextStyle(
                                    color: _dark,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ),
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
                  onPressed: _submit,
                  child: const Text(
                    'Submit request',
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