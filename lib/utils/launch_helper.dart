import 'package:flutter/material.dart';
import 'package:ragehayat/data/models.dart';
import 'package:ragehayat/utils/format.dart';
import 'package:url_launcher/url_launcher.dart';

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<void> _open(BuildContext context, Uri uri, String errorText) async {
  final messenger = ScaffoldMessenger.of(context);
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (!opened) {
    messenger.showSnackBar(SnackBar(content: Text(errorText)));
  }
}

Future<void> callHospital(BuildContext context, Hospital hospital) async {
  if (hospital.phone.isEmpty) {
    showMessage(context, 'No phone number is saved for ${hospital.name} yet.');
    return;
  }
  await _open(
    context,
    Uri(scheme: 'tel', path: hospital.phone),
    'Could not open the phone app.',
  );
}

Future<void> openHospitalMap(BuildContext context, Hospital hospital) {
  return _open(
    context,
    Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '${hospital.name}, ${hospital.area}, Abbottabad',
    }),
    'Could not open the map.',
  );
}

/// Shares the request without the patient's name.
Future<void> shareOnWhatsApp(BuildContext context, BloodRequest request) {
  final text = '${request.bloodGroup} blood needed: '
      '${formatUnits(request.units)} at ${request.hospital.name}, Abbottabad.\n'
      'Needed by ${formatDate(request.neededBy)}, '
      '${formatTime(request.neededBy)}.\n'
      'Urgency: ${request.urgency}. Request ID: ${request.code}.\n'
      'Shared from Rag-e-Hayat.';
  return _open(
    context,
    Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}'),
    'Could not open WhatsApp.',
  );
}
