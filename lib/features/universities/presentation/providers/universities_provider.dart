import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/features/universities/domain/entities/university_entity.dart';
import 'package:unirate/features/universities/domain/usecases/search_universities_usecase.dart';

// ── Filter state ──────────────────────────────────────────────────────────────

enum UniversitySortOrder { nameAsc, nameDesc }

class UniversityFilter {
  const UniversityFilter({
    this.query = '',
    this.country,
    this.sortOrder = UniversitySortOrder.nameAsc,
    this.showNearest = false,
  });

  final String query;
  final String? country;       // null = no country filter
  final UniversitySortOrder sortOrder;
  final bool showNearest;      // true = search by device-resolved country

  UniversityFilter copyWith({
    String? query,
    Object? country = _sentinel,  // allows clearing to null
    UniversitySortOrder? sortOrder,
    bool? showNearest,
  }) =>
      UniversityFilter(
        query: query ?? this.query,
        country: country == _sentinel ? this.country : country as String?,
        sortOrder: sortOrder ?? this.sortOrder,
        showNearest: showNearest ?? this.showNearest,
      );

  bool get isEmpty => query.isEmpty && country == null && !showNearest;
}

// Private sentinel so copyWith can distinguish "not provided" from null.
const _sentinel = Object();

// ── Filter notifier ───────────────────────────────────────────────────────────

class UniversityFilterNotifier extends StateNotifier<UniversityFilter> {
  UniversityFilterNotifier() : super(const UniversityFilter());

  void setQuery(String q) =>
      state = state.copyWith(query: q, showNearest: false);

  void setCountry(String? country) =>
      state = state.copyWith(country: country, query: '', showNearest: false);

  void setSortOrder(UniversitySortOrder order) =>
      state = state.copyWith(sortOrder: order);

  void setShowNearest(String detectedCountry) =>
      state = state.copyWith(
        showNearest: true,
        country: detectedCountry,
        query: '',
      );

  void clearAll() => state = const UniversityFilter();
}

final universityFilterProvider =
    StateNotifierProvider<UniversityFilterNotifier, UniversityFilter>(
  (ref) => UniversityFilterNotifier(),
);

// ── Result provider ───────────────────────────────────────────────────────────

/// Fetches and sorts universities based on the current [UniversityFilter].
/// Uses a 400 ms debounce on text queries to avoid hammering the API.
final universitiesProvider =
    FutureProvider.autoDispose<List<UniversityEntity>>((ref) async {
  final filter = ref.watch(universityFilterProvider);
  final useCase = ref.watch(searchUniversitiesUseCaseProvider);

  // Nothing entered yet — return empty so the screen shows a prompt
  if (filter.isEmpty) return [];

  // Debounce text queries only (country selection is instant)
  if (filter.query.isNotEmpty && filter.country == null) {
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }

  List<UniversityEntity> raw;

  if (filter.country != null && filter.country!.isNotEmpty) {
    // Country filter (also covers "nearest" path which sets a country)
    final result = await useCase.call(filter.country!);
    raw = result.fold((f) => throw Exception(f.message), (l) => l);
  } else {
    // Free-text search across the whole API
    final result = await useCase.call(filter.query.trim());
    raw = result.fold((f) => throw Exception(f.message), (l) => l);
  }

  // Client-side sort
  raw.sort((a, b) => filter.sortOrder == UniversitySortOrder.nameAsc
      ? a.name.compareTo(b.name)
      : b.name.compareTo(a.name));

  return raw;
});
