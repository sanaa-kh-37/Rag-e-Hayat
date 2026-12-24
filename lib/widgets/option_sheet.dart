import 'package:flutter/material.dart';

/// Bottom sheet with a list of choices. Returns the choice, or null if closed.
Future<String?> showOptionSheet(
    BuildContext context, {
      required String title,
      required List<String> options,
      required String selected,
    }) {
  const red = Color(0xFFBB2B29);
  const dark = Color(0xFF530404);

  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: const Color(0xFFFFF9F9),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              title,
              style: const TextStyle(
                color: dark,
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
                    title: Text(o, style: const TextStyle(color: dark)),
                    trailing: o == selected
                        ? const Icon(Icons.check_circle, color: red)
                        : null,
                    onTap: () => Navigator.pop(sheetContext, o),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
