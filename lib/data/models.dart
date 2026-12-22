// Data classes used across the app. When the backend is ready, these are the
// objects the API responses should be turned into.

class Hospital {
  const Hospital({
    required this.name,
    required this.area,
    required this.distanceKm,
    this.phone = '',
  });

  final String name;
  final String area;
  final double distanceKm;

  /// Blood bank number, e.g. '+92992XXXXXXX'. Empty means not added yet.
  final String phone;
}

class UserProfile {
  const UserProfile({
    required this.name,
    required this.area,
    required this.gender,
    required this.bloodGroup,
    required this.dateOfBirth,
    required this.lastDonation,
  });

  final String name;
  final String area;
  final String gender;
  final String bloodGroup;
  final DateTime dateOfBirth;
  final DateTime lastDonation;

  String get firstName => name.trim().split(' ').first;

  UserProfile withLastDonation(DateTime date) => UserProfile(
        name: name,
        area: area,
        gender: gender,
        bloodGroup: bloodGroup,
        dateOfBirth: dateOfBirth,
        lastDonation: date,
      );
}

/// Status of a request the user created.
enum RequestStatus {
  active('Active'),
  completed('Completed'),
  closed('Closed');

  const RequestStatus(this.label);
  final String label;
}

/// The user's own answer to someone else's request.
enum DonorReply { none, accepted, declined, donated }

/// A donor who accepted one of the user's requests.
class DonorResponse {
  const DonorResponse({
    required this.name,
    required this.bloodGroup,
    required this.distanceKm,
  });

  final String name;
  final String bloodGroup;
  final double distanceKm;
}

class BloodRequest {
  BloodRequest({
    required this.id,
    required this.patient,
    required this.bloodGroup,
    required this.units,
    required this.hospital,
    required this.urgency,
    required this.neededBy,
    this.note = '',
    this.verified = false,
    this.status = RequestStatus.active,
    this.reply = DonorReply.none,
    this.searchStep = 0,
    this.notified = 0,
    this.donors = const [],
  });

  final String id;
  final String patient;
  final String bloodGroup;
  final int units;
  final Hospital hospital;
  final String urgency;
  final String note;
  final bool verified;

  DateTime neededBy;
  RequestStatus status;
  DonorReply reply;

  /// 0 = 3 km, 1 = 7 km, 2 = whole region.
  int searchStep;
  int notified;
  List<DonorResponse> donors;

  bool get isUrgent => urgency == 'Critical' || urgency == 'Urgent';
  bool get isActive => status == RequestStatus.active;
}

class Donation {
  const Donation({
    required this.certificateId,
    required this.hospitalName,
    required this.bloodGroup,
    required this.units,
    required this.date,
  });

  final String certificateId;
  final String hospitalName;
  final String bloodGroup;
  final int units;
  final DateTime date;
}

/// Passed to the donor details screen.
class DonorDetailsArgs {
  const DonorDetailsArgs({required this.request, required this.donor});

  final BloodRequest request;
  final DonorResponse donor;
}
