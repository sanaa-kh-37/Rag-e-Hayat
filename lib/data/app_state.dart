import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:ragehayat/data/app_exception.dart';
import 'package:ragehayat/data/auth_service.dart';
import 'package:ragehayat/data/hospitals.dart' as data;
import 'package:ragehayat/data/models.dart';
import 'package:ragehayat/utils/format.dart';

/// Holds the data the screens share. It is saved in Cloud Firestore, and the
/// screens update by themselves when it changes, even from another phone.
///
/// users/{uid}                  profile and settings, private to the user
/// users/{uid}/donations/{id}   donation history, private to the user
/// requests/{id}                blood requests, visible to logged-in users
class AppState extends ChangeNotifier {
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

  static const Duration _timeout = Duration(seconds: 20);

  /// True while a task is running, so the app shows a loading overlay.
  bool busy = false;

  /// True once the user's data has arrived.
  bool loaded = false;

  String language = 'English';
  bool available = true;
  bool locationAllowed = false;
  bool requestAlerts = true;
  bool donationAlerts = true;
  bool profileComplete = false;
  UserProfile profile = const UserProfile();
  List<Donation> donations = const []; // newest first
  List<Hospital> get hospitals => data.hospitals;

  // Request documents as they are in Firestore
  Map<String, Json> _myDocs = const {};
  Map<String, Json> _openDocs = const {};
  Set<String> _declined = const {};

  // The same requests, ready for the screens
  List<BloodRequest> _mine = const [];
  List<BloodRequest> _others = const [];

  final List<StreamSubscription<Object?>> _listeners = [];
  final Set<String> _markedSeen = {};
  Timer? _clock;

  // ---------- Firestore locations ----------

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  String get _uid {
    final uid = AuthService.uid;
    if (uid == null) throw const AppException('Please log in first.');
    return uid;
  }

  DocumentReference<Json> get _userRef => _db.collection('users').doc(_uid);
  CollectionReference<Json> get _donationsRef =>
      _userRef.collection('donations');
  CollectionReference<Json> get _requestsRef => _db.collection('requests');

  // ---------- Reading ----------

  /// The user's own requests, newest first.
  List<BloodRequest> get myRequests => _mine;

  /// Requests from other people that the user can still respond to, nearest
  /// first.
  List<BloodRequest> get nearbyRequests => [
    for (final r in _others)
      if (r.isActive &&
          (r.reply == DonorReply.accepted ||
              (r.reply == DonorReply.none && r.donors.length < r.units)))
        r,
  ];

  /// The newest copy of a request that was passed to a screen.
  BloodRequest latest(BloodRequest request) {
    for (final r in _mine) {
      if (r.id == request.id) return r;
    }
    for (final r in _others) {
      if (r.id == request.id) return r;
    }
    return request;
  }

  /// The nearest unanswered request that suits the user's blood group.
  BloodRequest? get matchingRequest {
    for (final r in nearbyRequests) {
      if (r.reply == DonorReply.none && canDonateTo(r.bloodGroup)) return r;
    }
    return null;
  }

  bool canDonateTo(String patientGroup) =>
      (_canGiveTo[profile.bloodGroup] ?? const <String>[])
          .contains(patientGroup);

  /// Why the user can't accept [request], or null if they can.
  String? acceptBlockReason(BloodRequest request) {
    if (!request.isActive) return 'This request is no longer active.';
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

  int get daysSinceDonation {
    final last = profile.lastDonation;
    if (last == null) return cooldownDays;
    final now = DateTime.now();
    // UTC keeps the day count right in places with daylight saving time.
    final days = DateTime.utc(now.year, now.month, now.day)
        .difference(DateTime.utc(last.year, last.month, last.day))
        .inDays;
    return days < 0 ? 0 : days;
  }

  bool get inCooldown => daysSinceDonation < cooldownDays;

  DateTime get nextEligibleDate {
    final last = profile.lastDonation ?? DateTime.now();
    return DateTime(last.year, last.month, last.day + cooldownDays);
  }

  // ---------- Loading ----------

  void setBusy(bool value) {
    busy = value;
    notifyListeners();
  }

  /// Gets the user's data after login, then keeps it up to date.
  Future<void> load() async {
    await stopListening();
    final uid = _uid;
    final userRef = _userRef;
    final donationsQuery = _donationsRef;
    final myQuery = _requestsRef.where('requesterId', isEqualTo: uid);
    final openQuery =
    _requestsRef.where('neededBy', isGreaterThan: Timestamp.now());

    // Asks the server directly, so a connection problem shows up here
    const fromServer = GetOptions(source: Source.server);
    final user = await userRef.get(fromServer).timeout(_timeout);
    final lists = await Future.wait([
      donationsQuery.get(fromServer),
      myQuery.get(fromServer),
      openQuery.get(fromServer),
    ]).timeout(_timeout);

    _applyUser(user.data());
    _applyDonations(lists[0]);
    _myDocs = _toMap(lists[1]);
    _openDocs = _toMap(lists[2]);
    _markedSeen.clear();
    loaded = true;
    _rebuild();

    _listeners.addAll([
      userRef.snapshots().listen((doc) {
        _applyUser(doc.data());
        _rebuild();
      }, onError: _onListenError),
      donationsQuery.snapshots().listen((list) {
        _applyDonations(list);
        notifyListeners();
      }, onError: _onListenError),
      myQuery.snapshots().listen((list) {
        _myDocs = _toMap(list);
        _rebuild();
      }, onError: _onListenError),
      openQuery.snapshots().listen((list) {
        _openDocs = _toMap(list);
        _rebuild();
      }, onError: _onListenError),
    ]);
    // Keeps expiry times and the search distance right as time passes
    _clock = Timer.periodic(const Duration(seconds: 30), (_) => _rebuild());
  }

  void _onListenError(Object error) => debugPrint('Live update: $error');

  /// Must run before logging out, because the data is private to the user.
  Future<void> stopListening() async {
    _clock?.cancel();
    _clock = null;
    final listeners = [..._listeners];
    _listeners.clear();
    for (final listener in listeners) {
      await listener.cancel();
    }
  }

  Map<String, Json> _toMap(QuerySnapshot<Json> list) =>
      {for (final doc in list.docs) doc.id: doc.data()};

  void _applyUser(Json? json) {
    profileComplete = json != null;
    if (json == null) return; // a new user who hasn't set up a profile
    profile = UserProfile.fromJson(json);
    language = json['language'] as String;
    available = json['available'] as bool;
    locationAllowed = json['locationAllowed'] as bool;
    requestAlerts = json['requestAlerts'] as bool;
    donationAlerts = json['donationAlerts'] as bool;
    _declined = {for (final id in json['declined'] as List) id as String};
  }

  void _applyDonations(QuerySnapshot<Json> list) {
    donations = [for (final doc in list.docs) Donation.fromJson(doc.data())]
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Turns the Firestore documents into requests for the screens.
  void _rebuild() {
    final uid = AuthService.uid;
    if (uid == null) return;
    List<BloodRequest> read(Map<String, Json> docs) => [
      for (final doc in docs.entries)
        BloodRequest.fromJson(doc.key, doc.value,
            uid: uid, declined: _declined),
    ];

    _mine = read(_myDocs)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _others = [
      for (final r in read(_openDocs))
        if (r.requesterId != uid) r,
    ]..sort((a, b) {
      final byDistance =
      a.hospital.distanceKm.compareTo(b.hospital.distanceKm);
      return byDistance != 0 ? byDistance : a.neededBy.compareTo(b.neededBy);
    });
    notifyListeners();
    _markSeen(uid);
  }

  /// Tells the requester that this matching donor has been shown the request.
  void _markSeen(String uid) {
    if (!profileComplete || !available || !requestAlerts || inCooldown) return;
    for (final r in nearbyRequests) {
      if (r.reply != DonorReply.none || !canDonateTo(r.bloodGroup)) continue;
      if ((_openDocs[r.id]!['seenBy'] as List).contains(uid)) continue;
      if (!_markedSeen.add(r.id)) continue;
      _requestsRef
          .doc(r.id)
          .update({'seenBy': FieldValue.arrayUnion([uid])})
          .catchError(_onListenError);
    }
  }

  /// Forgets the user's data after logging out.
  void clear() {
    stopListening();
    loaded = false;
    profileComplete = false;
    available = true;
    locationAllowed = false;
    requestAlerts = true;
    donationAlerts = true;
    profile = const UserProfile();
    donations = const [];
    _declined = const {};
    _myDocs = const {};
    _openDocs = const {};
    _mine = const [];
    _others = const [];
    _markedSeen.clear();
    notifyListeners();
  }

  // ---------- Saving ----------

  /// Runs [work] as one step that either saves everything or nothing. [work]
  /// returns a message if it can't go ahead. Unlike a normal save, this fails
  /// when offline instead of waiting.
  Future<void> _save(Future<String?> Function(Transaction tx) work) async {
    final problem =
    await _db.runTransaction<String?>(work, timeout: _timeout).timeout(
      _timeout + const Duration(seconds: 5),
    );
    if (problem != null) throw AppException(problem);
  }

  // ---------- Profile and settings ----------

  /// Remembers the language picked before logging in.
  void chooseLanguage(String value) {
    language = value;
    notifyListeners();
  }

  Future<void> saveProfile(UserProfile value) async {
    final userRef = _userRef;
    await _save((tx) async {
      final old = await tx.get(userRef);
      if (old.exists) {
        tx.update(userRef, value.toJson());
      } else {
        tx.set(userRef, {
          ...value.toJson(),
          'language': language,
          'available': available,
          'locationAllowed': locationAllowed,
          'requestAlerts': requestAlerts,
          'donationAlerts': donationAlerts,
          'declined': <String>[],
        });
      }
      return null;
    });
    profile = value;
    profileComplete = true;
    _rebuild();
  }

  Future<void> _updateUser(Json changes) {
    final userRef = _userRef;
    return _save((tx) async {
      tx.update(userRef, changes);
      return null;
    });
  }

  Future<void> setLanguage(String value) => _updateUser({'language': value});
  Future<void> setAvailable(bool value) => _updateUser({'available': value});
  Future<void> setLocationAllowed(bool value) =>
      _updateUser({'locationAllowed': value});
  Future<void> setRequestAlerts(bool value) =>
      _updateUser({'requestAlerts': value});
  Future<void> setDonationAlerts(bool value) =>
      _updateUser({'donationAlerts': value});

  Future<void> setPermissions({required bool allowed}) => _updateUser({
    'locationAllowed': allowed,
    'requestAlerts': allowed,
    'donationAlerts': allowed,
  });

  /// Deletes the user's requests, donations and profile, and withdraws them
  /// from requests they accepted.
  Future<void> deleteAccount() async {
    final uid = _uid;
    final batch = _db.batch();
    final myDonations = await _donationsRef.get().timeout(_timeout);
    for (final doc in myDonations.docs) {
      batch.delete(doc.reference);
    }
    for (final id in _myDocs.keys) {
      batch.delete(_requestsRef.doc(id));
    }
    for (final r in _others) {
      if (r.reply == DonorReply.accepted) {
        batch.update(
            _requestsRef.doc(r.id), {'donors.$uid': FieldValue.delete()});
      }
    }
    batch.delete(_userRef);
    await stopListening();
    await batch.commit().timeout(_timeout);
  }

  // ---------- The user's own requests ----------

  Future<BloodRequest> createRequest({
    required String patient,
    required String bloodGroup,
    required int units,
    required Hospital hospital,
    required String urgency,
    required DateTime neededBy,
    required String note,
  }) async {
    final isDuplicate = _mine.any((r) =>
    r.isActive &&
        r.bloodGroup == bloodGroup &&
        r.patient.toLowerCase() == patient.toLowerCase());
    if (isDuplicate) {
      throw const AppException(
          'You already have an active request for this patient.');
    }

    final uid = _uid;
    final ref = _requestsRef.doc();
    final json = <String, dynamic>{
      'requesterId': uid,
      'code': 'RH-${ref.id.substring(0, 5).toUpperCase()}',
      'patient': patient,
      'bloodGroup': bloodGroup,
      'units': units,
      'hospitalId': hospital.id,
      'urgency': urgency,
      'neededBy': Timestamp.fromDate(neededBy),
      'note': note,
      'verified': false,
      'status': 'active',
      'donors': <String, dynamic>{},
      'donatedCount': 0,
      'seenBy': <String>[],
    };
    await _save((tx) async {
      tx.set(ref, {...json, 'createdAt': FieldValue.serverTimestamp()});
      return null;
    });
    return BloodRequest.fromJson(ref.id, json, uid: uid);
  }

  Future<void> _updateMyRequest(BloodRequest request, Json changes) {
    final ref = _requestsRef.doc(request.id);
    return _save((tx) async {
      final doc = await tx.get(ref);
      if (doc.data()?['status'] != 'active') {
        return 'This request is no longer active.';
      }
      tx.update(ref, changes);
      return null;
    });
  }

  Future<void> extendRequest(BloodRequest request) => _updateMyRequest(request, {
    'neededBy':
    Timestamp.fromDate(request.neededBy.add(const Duration(hours: 2))),
  });

  Future<void> closeRequest(BloodRequest request) =>
      _updateMyRequest(request, {'status': 'closed'});

  Future<void> deleteRequest(BloodRequest request) {
    final ref = _requestsRef.doc(request.id);
    return _save((tx) async {
      tx.delete(ref);
      return null;
    });
  }

  // ---------- Donating ----------

  Future<void> reply(BloodRequest request, DonorReply value) {
    final uid = _uid;
    final userRef = _userRef;
    final ref = _requestsRef.doc(request.id);

    return _save((tx) async {
      final json = (await tx.get(ref)).data();
      if (json == null) return 'This request was deleted.';
      final current =
      BloodRequest.fromJson(request.id, json, uid: uid, declined: _declined);
      if (current.reply == DonorReply.donated) {
        return 'You have already donated for this request.';
      }

      if (value == DonorReply.accepted) {
        if (current.reply == DonorReply.accepted) return null;
        final reason = acceptBlockReason(current);
        if (reason != null) return reason;
        if (current.donors.length >= current.units) {
          return 'Enough donors have already accepted.';
        }
        tx.update(ref, {
          'donors.$uid': {
            'name': shortName(profile.name),
            'bloodGroup': profile.bloodGroup,
            'status': 'accepted',
          },
        });
        tx.update(userRef, {'declined': FieldValue.arrayRemove([request.id])});
        return null;
      }

      if (current.reply == DonorReply.accepted) {
        tx.update(ref, {'donors.$uid': FieldValue.delete()});
      }
      tx.update(userRef, {
        'declined': value == DonorReply.declined
            ? FieldValue.arrayUnion([request.id])
            : FieldValue.arrayRemove([request.id]),
      });
      return null;
    });
  }

  /// Records the donation, starts the cooldown, and completes the request once
  /// all its units are in.
  Future<Donation> completeDonation(BloodRequest request) async {
    if (inCooldown) {
      throw const AppException('You have already recorded a recent donation.');
    }
    final uid = _uid;
    final userRef = _userRef;
    final ref = _requestsRef.doc(request.id);
    final donationRef = _donationsRef.doc(request.id);
    final donation = Donation(
      certificateId:
      'RH-CERT-${donationRef.id.substring(0, 5).toUpperCase()}',
      hospitalName: request.hospital.name,
      bloodGroup: profile.bloodGroup,
      units: 1,
      date: DateTime.now(),
    );

    await _save((tx) async {
      final json = (await tx.get(ref)).data();
      if (json == null) return 'This request was deleted.';
      final mine = (json['donors'] as Map)[uid] as Map?;
      if (mine?['status'] == 'donated') {
        return 'This donation is already recorded.';
      }
      if (mine == null) return 'Accept the request first.';

      final donated = (json['donatedCount'] as int) + 1;
      final isComplete =
          json['status'] == 'active' && donated >= (json['units'] as int);
      tx.update(ref, {
        'donors.$uid.status': 'donated',
        'donatedCount': donated,
        if (isComplete) 'status': 'completed',
      });
      tx.set(donationRef, donation.toJson());
      tx.update(userRef, {'lastDonation': dateToJson(donation.date)});
      return null;
    });
    return donation;
  }

  @override
  void dispose() {
    stopListening();
    super.dispose();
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
