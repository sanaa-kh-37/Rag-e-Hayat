import 'package:flutter/widgets.dart';
import 'package:ragehayat/data/models.dart';
import 'package:ragehayat/utils/format.dart';

/// Hospitals shown in the app. Add each blood bank's confirmed phone number
/// here and the Call button will open the dialer with it.
const List<Hospital> hospitals = [
  Hospital(
    name: 'Ayub Teaching Hospital',
    area: 'Mandian',
    distanceKm: 2.4,
    phone: '',
  ),
  Hospital(
    name: 'District Headquarters Hospital',
    area: 'Abbottabad City',
    distanceKm: 3.7,
    phone: '',
  ),
  Hospital(
    name: 'Combined Military Hospital',
    area: 'Abbottabad Cantt',
    distanceKm: 4.1,
    phone: '',
  ),
];

/// Holds everything the screens share. Data lives in memory only, so it resets
/// when the app restarts. Later, replace the method bodies with API calls.
class AppState extends ChangeNotifier {
  AppState() {
    final now = DateTime.now();
    final base = DateTime(now.year, now.month, now.day, now.hour);

    _nearby = [
      BloodRequest(
        id: 'RH-0247',
        patient: 'Hamza R.',
        bloodGroup: 'B+',
        units: 2,
        hospital: hospitals[0],
        urgency: 'Urgent',
        neededBy: base.add(const Duration(hours: 5)),
        verified: true,
      ),
      BloodRequest(
        id: 'RH-0246',
        patient: 'Usman T.',
        bloodGroup: 'O+',
        units: 1,
        hospital: hospitals[1],
        urgency: 'Normal',
        neededBy: base.add(const Duration(hours: 9)),
        verified: true,
      ),
      BloodRequest(
        id: 'RH-0245',
        patient: 'Maryam S.',
        bloodGroup: 'A-',
        units: 2,
        hospital: hospitals[2],
        urgency: 'Normal',
        neededBy: base.add(const Duration(hours: 30)),
        verified: true,
      ),
    ];

    _myRequests = [
      BloodRequest(
        id: 'RH-0248',
        patient: 'Sara K.',
        bloodGroup: 'O+',
        units: 2,
        hospital: hospitals[0],
        urgency: 'Urgent',
        neededBy: base.add(const Duration(hours: 6)),
        note: 'Contact the blood bank on arrival.',
        verified: true,
        searchStep: 1,
        notified: 18,
        donors: const [
          DonorResponse(name: 'Hina A.', bloodGroup: 'O+', distanceKm: 2.1),
        ],
      ),
    ];
  }

  static const int cooldownDays = 90;

  // Recipient blood groups each donor group can give red cells to.
  static const Map<String, List<String>> _canGiveTo = {
    'O-': ['O-', 'O+', 'A-', 'A+', 'B-', 'B+', 'AB-', 'AB+'],
    'O+': ['O+', 'A+', 'B+', 'AB+'],
    'A-': ['A-', 'A+', 'AB-', 'AB+'],
    'A+': ['A+', 'AB+'],
    'B-': ['B-', 'B+', 'AB-', 'AB+'],
    'B+': ['B+', 'AB+'],
    'AB-': ['AB-', 'AB+'],
    'AB+': ['AB+'],
  };

  String language = 'English';
  String phone = '';
  bool available = true;
  bool locationAllowed = false;
  bool requestAlerts = true;
  bool donationAlerts = true;

  UserProfile profile = UserProfile(
    name: 'Ayesha Khan',
    area: 'Jinnahabad, Abbottabad',
    gender: 'Woman',
    bloodGroup: 'B+',
    dateOfBirth: DateTime(1998, 5, 14),
    lastDonation: DateTime(2026, 9, 12),
  );

  late final List<BloodRequest> _nearby;
  late final List<BloodRequest> _myRequests;
  final List<Donation> _donations = [
    Donation(
      certificateId: 'RH-CERT-0020',
      hospitalName: 'District Headquarters Hospital',
      bloodGroup: 'B+',
      units: 1,
      date: DateTime(2026, 9, 12),
    ),
  ];
  int _nextRequestNumber = 249;

  /// Newest first.
  List<BloodRequest> get myRequests => List.unmodifiable(_myRequests);

  /// Newest first.
  List<Donation> get donations => List.unmodifiable(_donations);

  /// Requests from other people that the user can still respond to.
  List<BloodRequest> get nearbyRequests => _nearby
      .where((r) =>
          r.reply == DonorReply.none || r.reply == DonorReply.accepted)
      .toList();

  /// The nearest unanswered request that suits the user's blood group.
  BloodRequest? get matchingRequest {
    for (final r in _nearby) {
      if (r.reply == DonorReply.none && canDonateTo(r.bloodGroup)) return r;
    }
    return null;
  }

  /// Used when a donor screen is opened without a request.
  BloodRequest get defaultNearbyRequest => matchingRequest ?? _nearby.first;

  /// Why the user can't accept [request], or null if they can.
  String? acceptBlockReason(BloodRequest request) {
    if (!canDonateTo(request.bloodGroup)) {
      return 'Your blood group (${profile.bloodGroup}) can’t be used for this '
          '${request.bloodGroup} request.';
    }
    if (inCooldown) {
      return 'You donated recently. Your estimated next date is '
          '${formatDate(nextEligibleDate)}.';
    }
    return null;
  }

  bool canDonateTo(String patientGroup) =>
      (_canGiveTo[profile.bloodGroup] ?? const <String>[])
          .contains(patientGroup);

  int get daysSinceDonation {
    final now = DateTime.now();
    final last = profile.lastDonation;
    // UTC keeps the day count right in places with daylight saving time.
    final days = DateTime.utc(now.year, now.month, now.day)
        .difference(DateTime.utc(last.year, last.month, last.day))
        .inDays;
    return days < 0 ? 0 : days;
  }

  bool get inCooldown => daysSinceDonation < cooldownDays;

  DateTime get nextEligibleDate {
    final last = profile.lastDonation;
    return DateTime(last.year, last.month, last.day + cooldownDays);
  }

  void setLanguage(String value) {
    language = value;
    notifyListeners();
  }

  void setPhone(String digits) {
    phone = digits;
    notifyListeners();
  }

  void setAvailable(bool value) {
    available = value;
    notifyListeners();
  }

  void setLocationAllowed(bool value) {
    locationAllowed = value;
    notifyListeners();
  }

  void setRequestAlerts(bool value) {
    requestAlerts = value;
    notifyListeners();
  }

  void setDonationAlerts(bool value) {
    donationAlerts = value;
    notifyListeners();
  }

  void saveProfile(UserProfile value) {
    profile = value;
    notifyListeners();
  }

  BloodRequest createRequest({
    required String patient,
    required String bloodGroup,
    required int units,
    required Hospital hospital,
    required String urgency,
    required DateTime neededBy,
    required String note,
  }) {
    final request = BloodRequest(
      id: 'RH-${_nextRequestNumber.toString().padLeft(4, '0')}',
      patient: patient,
      bloodGroup: bloodGroup,
      units: units,
      hospital: hospital,
      urgency: urgency,
      neededBy: neededBy,
      note: note,
    );
    _nextRequestNumber++;
    _myRequests.insert(0, request);
    notifyListeners();
    return request;
  }

  void extendRequest(BloodRequest request) {
    request.neededBy = request.neededBy.add(const Duration(hours: 2));
    notifyListeners();
  }

  void closeRequest(BloodRequest request) {
    request.status = RequestStatus.closed;
    notifyListeners();
  }

  void reply(BloodRequest request, DonorReply value) {
    request.reply = value;
    notifyListeners();
  }

  /// Records the donation and starts the cooldown.
  Donation completeDonation(BloodRequest request) {
    final now = DateTime.now();
    final donation = Donation(
      certificateId:
          'RH-CERT-${(20 + _donations.length).toString().padLeft(4, '0')}',
      hospitalName: request.hospital.name,
      bloodGroup: profile.bloodGroup,
      units: 1,
      date: now,
    );
    _donations.insert(0, donation);
    request.reply = DonorReply.donated;
    profile = profile.withLastDonation(now);
    notifyListeners();
    return donation;
  }
}

/// Makes [AppState] available to every screen.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  /// Use in build: the screen refreshes whenever the data changes.
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Use in button callbacks: reads the data without listening to it.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
