import 'package:equatable/equatable.dart';

class LocationEntity extends Equatable {
  const LocationEntity({required this.lat, required this.lng, this.label});
  final double lat;
  final double lng;
  final String? label;

  @override
  List<Object?> get props => [lat, lng];
}

class NearbyUniversityEntity extends Equatable {
  const NearbyUniversityEntity({
    required this.name,
    required this.location,
    this.country,
    this.website,
  });

  final String name;
  final LocationEntity location;
  final String? country;
  final String? website;

  @override
  List<Object?> get props => [name, location];
}
