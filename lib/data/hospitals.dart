import 'package:ragehayat/data/models.dart';

/// Hospitals in the app. Add each blood bank's confirmed phone number here and
/// the Call button will open the dialer with it. Don't change the IDs, because
/// saved requests use them.
const List<Hospital> hospitals = [
  Hospital(
    id: 1,
    name: 'Ayub Teaching Hospital',
    area: 'Mandian',
    distanceKm: 2.4,
    phone: '',
  ),
  Hospital(
    id: 2,
    name: 'District Headquarters Hospital',
    area: 'Abbottabad City',
    distanceKm: 3.7,
    phone: '',
  ),
  Hospital(
    id: 3,
    name: 'Combined Military Hospital',
    area: 'Abbottabad Cantt',
    distanceKm: 4.1,
    phone: '',
  ),
];

Hospital hospitalById(int id) => hospitals.firstWhere(
      (h) => h.id == id,
      orElse: () => hospitals.first,
    );
