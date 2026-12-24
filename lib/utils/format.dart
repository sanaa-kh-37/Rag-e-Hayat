const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

const List<String> _weekdays = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday',
  'Friday', 'Saturday', 'Sunday',
];

/// 12 Sep 2026
String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// TUESDAY, 22 DEC
String formatHeaderDate(DateTime d) =>
    '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}'
        .toUpperCase();

/// 6:00 PM
String formatTime(DateTime d) {
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final minute = d.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${d.hour >= 12 ? 'PM' : 'AM'}';
}

/// Today, Tomorrow or 24 Dec
String formatDay(DateTime d) {
  final now = DateTime.now();
  bool sameDay(DateTime other) =>
      d.year == other.year && d.month == other.month && d.day == other.day;
  if (sameDay(now)) return 'Today';
  if (sameDay(DateTime(now.year, now.month, now.day + 1))) return 'Tomorrow';
  return '${d.day} ${_months[d.month - 1]}';
}

/// Today by 6:00 PM
String formatNeededBy(DateTime d) => '${formatDay(d)} by ${formatTime(d)}';

String formatUnits(int units) => units == 1 ? '1 unit' : '$units units';

/// 3001234567 becomes +92 300 123 4567
String formatPhone(String digits) {
  if (digits.length != 10) return '+92 $digits';
  return '+92 ${digits.substring(0, 3)} ${digits.substring(3, 6)} '
      '${digits.substring(6)}';
}

/// "Hina Ahmed" becomes "Hina A." so full names stay private.
String shortName(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.length < 2) return parts.first;
  return '${parts.first} ${parts.last.substring(0, 1).toUpperCase()}.';
}
