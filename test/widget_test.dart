import 'package:flutter_test/flutter_test.dart';
import 'package:ragehayat/data/app_state.dart';
import 'package:ragehayat/data/models.dart';
import 'package:ragehayat/main.dart';

void main() {
  testWidgets('Splash screen opens the language screen', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Rag-e-Hayat'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Choose your language'), findsOneWidget);
  });

  test('A new request is saved with the details entered', () {
    final app = AppState();
    final request = app.createRequest(
      patient: 'Ali R.',
      bloodGroup: 'A+',
      units: 3,
      hospital: hospitals[1],
      urgency: 'Critical',
      neededBy: DateTime.now().add(const Duration(hours: 4)),
      note: '',
    );

    expect(app.myRequests.first, same(request));
    expect(request.id, 'RH-0249');
    expect(request.patient, 'Ali R.');
    expect(request.units, 3);
  });

  test('Extending adds two hours and closing stops the request', () {
    final app = AppState();
    final request = app.myRequests.first;
    final before = request.neededBy;

    app.extendRequest(request);
    expect(request.neededBy.difference(before), const Duration(hours: 2));

    app.closeRequest(request);
    expect(request.status, RequestStatus.closed);
  });

  test('Donating updates the history and starts the cooldown', () {
    final app = AppState();
    final request = app.nearbyRequests.first;
    final count = app.donations.length;

    app.completeDonation(request);

    expect(app.donations.length, count + 1);
    expect(app.inCooldown, isTrue);
    expect(app.nearbyRequests.contains(request), isFalse);
  });

  test('A B+ donor can only help B+ and AB+ patients', () {
    final app = AppState();
    expect(app.canDonateTo('B+'), isTrue);
    expect(app.canDonateTo('AB+'), isTrue);
    expect(app.canDonateTo('O+'), isFalse);
    expect(app.canDonateTo('A-'), isFalse);
  });
}
