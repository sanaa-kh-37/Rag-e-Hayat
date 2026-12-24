import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ragehayat/data/app_state.dart';
import 'package:ragehayat/data/models.dart';
import 'package:ragehayat/utils/format.dart';
import 'package:ragehayat/utils/validators.dart';

/// A request document as it is saved in Firestore.
Map<String, dynamic> _document({Duration neededIn = const Duration(hours: 5)}) {
  final now = DateTime.now();
  return {
    'requesterId': 'ali',
    'code': 'RH-7KQ2M',
    'patient': 'Sara K.',
    'bloodGroup': 'B+',
    'units': 2,
    'hospitalId': 1,
    'urgency': 'Urgent',
    'neededBy': Timestamp.fromDate(now.add(neededIn)),
    'createdAt': Timestamp.fromDate(now.subtract(const Duration(minutes: 11))),
    'note': '',
    'verified': false,
    'status': 'active',
    'donatedCount': 0,
    'seenBy': ['hina'],
    'donors': {
      'hina': {'name': 'Hina A.', 'bloodGroup': 'B+', 'status': 'accepted'},
    },
  };
}

void main() {
  test('Reads a request from Firestore', () {
    final request = BloodRequest.fromJson('abc', _document(), uid: 'hina');
    expect(request.hospital.name, 'Ayub Teaching Hospital');
    expect(request.reply, DonorReply.accepted);
    expect(request.donors.single.name, 'Hina A.');
    expect(request.notified, 1);
    expect(request.searchStep, 1);
  });

  test('Shows declined and expired requests correctly', () {
    final declined = BloodRequest.fromJson('abc', _document(),
        uid: 'omar', declined: {'abc'});
    expect(declined.reply, DonorReply.declined);

    final expired = BloodRequest.fromJson(
        'abc', _document(neededIn: const Duration(hours: -1)),
        uid: 'omar');
    expect(expired.status, RequestStatus.closed);
  });

  test('A B+ donor can only help B+ and AB+ patients', () {
    final app = AppState()..profile = const UserProfile(bloodGroup: 'B+');
    expect(app.canDonateTo('B+'), isTrue);
    expect(app.canDonateTo('AB+'), isTrue);
    expect(app.canDonateTo('O+'), isFalse);
    expect(app.canDonateTo('A-'), isFalse);
  });

  test('A donation starts the cooldown', () {
    final app = AppState();
    expect(app.inCooldown, isFalse);
    app.profile = UserProfile(lastDonation: DateTime.now());
    expect(app.inCooldown, isTrue);
  });

  test('Checks form details and shortens names', () {
    expect(validateEmail('ayesha@example.com'), isNull);
    expect(validateEmail('ayesha@'), isNotNull);
    expect(isValidMobile('3001234567'), isTrue);
    expect(isValidMobile('03001234567'), isFalse);
    expect(shortName('Hina Ahmed'), 'Hina A.');
  });
}
