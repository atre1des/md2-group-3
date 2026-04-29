import 'package:unirate/features/map/domain/entities/location_entity.dart';
import 'package:unirate/features/universities/domain/entities/university_entity.dart';

// ── City coordinates ─────────────────────────────────────────────────────────

const _cities = {
  'Astana':    (lat: 51.1694, lng: 71.4491),
  'Almaty':    (lat: 43.2220, lng: 76.8512),
  'Karaganda': (lat: 49.8047, lng: 73.1094),
  'Aktobe':    (lat: 50.2839, lng: 57.1670),
  'Shymkent':  (lat: 42.3417, lng: 69.5901),
  'Turkistan': (lat: 43.2975, lng: 68.2578),
  'Pavlodar':  (lat: 52.2873, lng: 76.9674),
  'Oskemen':   (lat: 50.0000, lng: 82.6167),
  'Petropavl': (lat: 54.8685, lng: 69.1458),
  'Kostanay':  (lat: 53.2140, lng: 63.6240),
  'Uralsk':    (lat: 51.2333, lng: 51.3833),
  'Taraz':     (lat: 42.9000, lng: 71.3667),
  'Aktau':     (lat: 43.6500, lng: 51.1667),
  'Kyzylorda': (lat: 44.8500, lng: 65.5000),
  'Rudny':     (lat: 52.9667, lng: 63.1333),
  'Zhezkazgan':(lat: 47.7975, lng: 67.7642),
};

// ── Raw university data ───────────────────────────────────────────────────────

const List<({String name, String city})> kKazakhstanUniversitiesRaw = [
  // Astana
  (name: 'Nazarbayev University', city: 'Astana'),
  (name: 'L.N. Gumilyov Eurasian National University', city: 'Astana'),
  (name: 'Maqsut Narikbayev University', city: 'Astana'),
  (name: 'Astana IT University', city: 'Astana'),
  (name: 'Esil University', city: 'Astana'),
  (name: 'Turan-Astana University', city: 'Astana'),
  // Almaty
  (name: 'Al-Farabi Kazakh National University', city: 'Almaty'),
  (name: 'Satbayev University', city: 'Almaty'),
  (name: 'Kazakh-British Technical University', city: 'Almaty'),
  (name: 'KIMEP University', city: 'Almaty'),
  (name: 'Narxoz University', city: 'Almaty'),
  (name: 'Almaty Management University', city: 'Almaty'),
  (name: 'Caspian University', city: 'Almaty'),
  (name: 'International University of Information Technologies', city: 'Almaty'),
  (name: 'Kazakh-German University', city: 'Almaty'),
  (name: 'Turan University', city: 'Almaty'),
  // Other cities
  (name: 'Karaganda Buketov University', city: 'Karaganda'),
  (name: 'Karaganda Technical University named after Abylkas Saginov', city: 'Karaganda'),
  (name: 'K. Zhubanov Aktobe Regional University', city: 'Aktobe'),
  (name: 'West Kazakhstan Medical University named after Marat Ospanov', city: 'Aktobe'),
  (name: 'M. Auezov South Kazakhstan University', city: 'Shymkent'),
  (name: 'South Kazakhstan Medical Academy', city: 'Shymkent'),
  (name: 'Shymkent University', city: 'Shymkent'),
  (name: 'International Kazakh-Turkish University named after Khoja Ahmed Yasawi', city: 'Turkistan'),
  (name: 'Toraighyrov University', city: 'Pavlodar'),
  (name: 'East Kazakhstan Technical University named after D. Serikbayev', city: 'Oskemen'),
  (name: 'North Kazakhstan University named after Manash Kozybayev', city: 'Petropavl'),
  (name: 'Kostanay Regional University named after Akhmet Baitursynov', city: 'Kostanay'),
  (name: 'West Kazakhstan Agrarian-Technical University named after Zhangir Khan', city: 'Uralsk'),
  (name: 'Taraz Regional University named after M.H. Dulaty', city: 'Taraz'),
  (name: 'Yessenov University', city: 'Aktau'),
  (name: 'Kyzylorda University named after Korkyt Ata', city: 'Kyzylorda'),
  (name: 'Rudny Industrial Institute', city: 'Rudny'),
  (name: 'Zhezkazgan University named after O.A. Baikonurov', city: 'Zhezkazgan'),
];

// ── UniversityEntity list (for search feature) ───────────────────────────────

final List<UniversityEntity> kKazakhstanUniversities = kKazakhstanUniversitiesRaw
    .map(
      (u) => UniversityEntity(
        name: u.name,
        country: 'Kazakhstan',
        alphaTwoCode: 'KZ',
        stateProvince: u.city,
      ),
    )
    .toList();

// ── NearbyUniversityEntity list (for map feature) ────────────────────────────

/// All 34 KZ universities with pinned city-level coordinates, ready for the map.
final List<NearbyUniversityEntity> kKazakhstanMapUniversities = () {
  final result = <NearbyUniversityEntity>[];
  // Slightly offset universities sharing the same city so markers don't stack.
  final cityCount = <String, int>{};
  for (final u in kKazakhstanUniversitiesRaw) {
    final base = _cities[u.city];
    if (base == null) continue;
    final idx = cityCount[u.city] ?? 0;
    cityCount[u.city] = idx + 1;
    // Spread markers within ~300 m of city centre
    final latOffset = (idx ~/ 3) * 0.003 * ((idx % 2 == 0) ? 1 : -1);
    final lngOffset = (idx % 3) * 0.003 * ((idx % 2 == 0) ? 1 : -1);
    result.add(NearbyUniversityEntity(
      name: u.name,
      location: LocationEntity(
        lat: base.lat + latOffset,
        lng: base.lng + lngOffset,
      ),
      country: 'Kazakhstan',
    ));
  }
  return result;
}();
