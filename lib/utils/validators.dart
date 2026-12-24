String? validateEmail(String? value) {
  final email = (value ?? '').trim();
  if (email.isEmpty) return 'Enter your email.';
  final isValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  return isValid ? null : 'Enter a valid email address.';
}

String? validateNewPassword(String? value) {
  if ((value ?? '').length < 6) return 'Use at least 6 characters.';
  return null;
}

/// A Pakistani mobile number without +92 or the first 0.
bool isValidMobile(String digits) => RegExp(r'^3\d{9}$').hasMatch(digits);
