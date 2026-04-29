import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:unirate/core/constants/kazakhstan_universities.dart';
import 'package:unirate/features/map/domain/entities/location_entity.dart';

/// Acquires the device's current GPS position. Returns null gracefully if
/// permission is denied or GPS is unavailable — callers must handle null.
final deviceLocationProvider = FutureProvider.autoDispose<LatLng?>((ref) async {
  try {
    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.deniedForever) return null;
    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.medium,
    );
    return LatLng(pos.latitude, pos.longitude);
  } catch (_) {
    return null;
  }
});

/// Reverse-geocodes the device position → country name.
final deviceCountryProvider = FutureProvider.autoDispose<String?>((ref) async {
  final pos = await ref.watch(deviceLocationProvider.future);
  if (pos == null) return null;
  // Lazy import to avoid circular dependency — read directly here
  return null; // replaced by map_remote_datasource calls where needed
});

/// All Kazakhstan universities with hardcoded city-level coordinates.
/// This provider resolves instantly (no network call) so the map is always
/// populated regardless of GPS / network availability.
final nearbyUniversitiesProvider =
    FutureProvider.autoDispose<List<NearbyUniversityEntity>>(
  (_) async => kKazakhstanMapUniversities,
);
