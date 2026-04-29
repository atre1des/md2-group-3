import 'package:equatable/equatable.dart';

class UniversityEntity extends Equatable {
  const UniversityEntity({
    required this.name,
    required this.country,
    required this.alphaTwoCode,
    this.webPages = const [],
    this.domains = const [],
    this.stateProvince,
  });

  final String name;
  final String country;
  final String alphaTwoCode;
  final List<String> webPages;
  final List<String> domains;
  final String? stateProvince;

  @override
  List<Object?> get props => [name, country, alphaTwoCode];
}
