import 'package:flutter/material.dart';
import 'package:ragehayat/widgets/form_text_field.dart';

/// Asks for the password before deleting the account. Returns it, or null if
/// the user cancels.
class PasswordDialog extends StatefulWidget {
  const PasswordDialog({super.key});

  @override
  State<PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<PasswordDialog> {
  final TextEditingController _password = TextEditingController();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _confirm() {
    if (_form.currentState!.validate()) Navigator.pop(context, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete your account?'),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'This can’t be undone. Enter your password to confirm.',
            ),
            const SizedBox(height: 16),
            FormTextField(
              label: 'Password',
              controller: _password,
              isPassword: true,
              validator: (v) =>
              (v ?? '').isEmpty ? 'Enter your password.' : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _confirm, child: const Text('Delete account')),
      ],
    );
  }
}
