// Data classes used across the app. Each fromJson reads a Firestore document.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ragehayat/data/hospitals.dart';

typedef Json = Map<String, dynamic>;

/// 2026-09-12, the date format saved in Firestore.
String dateToJson(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';

DateTime? _dateFromJson(dynamic value) =>
    value is String ? DateTime.parse(value) : null;

class Hospital {
  const Hospital({
    required this.id,
    required this.name,
    required this.area,
    required this.distanceKm,
    this.phone = '',
  });

  final int id;
  final String name;
  final String area;
  final double distanceKm;

  /// Blood bank number. Empty means it hasn't been added to hospitals.dart yet.
  final String phone;
}

class UserProfile {
  const UserProfile({
    this.name = '',
    this.phone = '',
    this.area = '',
    this.gender = '',
    this.bloodGroup = '',
    this.dateOfBirth,
    this.lastDonation,
  });

  factory UserProfile.fromJson(Json json) => UserProfile(
    name: json['name'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    area: json['area'] as String? ?? '',
    gender: json['gender'] as String? ?? '',
    bloodGroup: json['bloodGroup'] as String? ?? '',
    dateOfBirth: _dateFromJson(json['dateOfBirth']),
    lastDonation: _dateFromJson(json['lastDonation']),
  );

  final String name;
  final String phone;
  final String area;
  final String gender;
  final String bloodGroup;
  final DateTime? dateOfBirth;

  /// Null if the user has never donated.
  final DateTime? lastDonation;

  String get firstName => name.trim().split(' ').first;

  Json toJson() => {
    'name': name,
    'phone': phone,
    'area': area,
    'gender': gender,
    'bloodGroup': bloodGroup,
    if (dateOfBirth != null) 'dateOfBirth': dateToJson(dateOfBirth!),
    'lastDonation': lastDonation == null ? null : dateToJson(lastDonation!),
  };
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
  const BloodRequest({
    required this.id,
    required this.code,
    required this.requesterId,
    required this.patient,
    required this.bloodGroup,
    required this.units,
    required this.hospital,
    required this.urgency,
    required this.neededBy,
    required this.createdAt,
    required this.note,
    required this.verified,
    required this.status,
    required this.reply,
    required this.searchStep,
    required this.notified,
    required this.donors,
  });

  /// Reads a request document as seen by the user [uid]. [declined] holds the
  /// IDs of requests this user has declined.
  factory BloodRequest.fromJson(
      String id,
      Json json, {
        required String uid,
        Set<String> declined = const {},
      }) {
    final hospital = hospitalById(json['hospitalId'] as int);
    final donors = json['donors'] as Map;
    final myStatus = (donors[uid] as Map?)?['status'] as String?;
    final urgency = json['urgency'] as String;
    final neededBy = (json['neededBy'] as Timestamp).toDate();
    final createdAt =
        (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();

    // Requests stop on their own once the needed-by time has passed
    var status = RequestStatus.values.byName(json['status'] as String);
    if (status == RequestStatus.active && !neededBy.isAfter(DateTime.now())) {
      status = RequestStatus.closed;
    }

    final DonorReply reply;
    if (myStatus != null) {
      reply = DonorReply.values.byName(myStatus);
    } else {
      reply = declined.contains(id) ? DonorReply.declined : DonorReply.none;
    }

    // The search widens every 10 minutes. Critical requests go wide at once.
    final minutes = DateTime.now().difference(createdAt).inMinutes;
    final searchStep = urgency == 'Critical' || minutes >= 20
        ? 2
        : (minutes >= 10 ? 1 : 0);

    return BloodRequest(
      id: id,
      code: json['code'] as String,
      requesterId: json['requesterId'] as String,
      patient: json['patient'] as String,
      bloodGroup: json['bloodGroup'] as String,
      units: json['units'] as int,
      hospital: hospital,
      urgency: urgency,
      neededBy: neededBy,
      createdAt: createdAt,
      note: json['note'] as String,
      verified: json['verified'] as bool,
      status: status,
      reply: reply,
      searchStep: searchStep,
      notified: (json['seenBy'] as List).length,
      donors: [
        for (final donor in donors.values)
          DonorResponse(
            name: (donor as Map)['name'] as String,
            bloodGroup: donor['bloodGroup'] as String,
            distanceKm: hospital.distanceKm,
          ),
      ],
    );
  }

  /// Firestore document ID.
  final String id;

  /// ID shown to people, such as RH-7KQ2M.
  final String code;
  final String requesterId;
  final String patient;
  final String bloodGroup;
  final int units;
  final Hospital hospital;
  final String urgency;
  final DateTime neededBy;
  final DateTime createdAt;
  final String note;
  final bool verified;
  final RequestStatus status;
  final DonorReply reply;

  /// 0 = 3 km, 1 = 7 km, 2 = whole region.
  final int searchStep;

  /// Matching donors whose app has shown them this request.
  final int notified;
  final List<DonorResponse> donors;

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

  factory Donation.fromJson(Json json) => Donation(
    certificateId: json['certificateId'] as String,
    hospitalName: json['hospitalName'] as String,
    bloodGroup: json['bloodGroup'] as String,
    units: json['units'] as int,
    date: DateTime.parse(json['date'] as String),
  );

  Json toJson() => {
    'certificateId': certificateId,
    'hospitalName': hospitalName,
    'bloodGroup': bloodGroup,
    'units': units,
    'date': dateToJson(date),
  };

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
