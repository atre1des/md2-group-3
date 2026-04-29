import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/features/teachers/domain/entities/teacher_entity.dart';
import 'package:unirate/features/teachers/domain/repositories/teachers_repository.dart';

/// Real-time stream of teachers, optionally filtered by university.
final teachersStreamProvider = StreamProvider.autoDispose
    .family<List<TeacherEntity>, String?>((ref, universityName) {
  return ref
      .watch(teachersRepositoryProvider)
      .watchTeachers(universityName: universityName);
});

// ── Client-side filter state ──────────────────────────────────────────────────

enum TeacherSortOrder { highestRated, lowestRated, mostReviewed }

class TeacherFilterState {
  const TeacherFilterState({
    this.query = '',
    this.selectedCourse,
    this.sortOrder = TeacherSortOrder.highestRated,
  });

  final String query;
  final String? selectedCourse;
  final TeacherSortOrder sortOrder;

  bool get isEmpty => query.isEmpty && selectedCourse == null;

  TeacherFilterState copyWith({
    String? query,
    Object? selectedCourse = _sentinel,
    TeacherSortOrder? sortOrder,
  }) =>
      TeacherFilterState(
        query: query ?? this.query,
        selectedCourse: selectedCourse == _sentinel ? this.selectedCourse : selectedCourse as String?,
        sortOrder: sortOrder ?? this.sortOrder,
      );
}

const _sentinel = Object();

class TeacherFilterNotifier extends StateNotifier<TeacherFilterState> {
  TeacherFilterNotifier() : super(const TeacherFilterState());

  void setQuery(String q) => state = state.copyWith(query: q);
  void setCourse(String? c) => state = state.copyWith(selectedCourse: c);
  void setSortOrder(TeacherSortOrder o) => state = state.copyWith(sortOrder: o);
  void clearAll() => state = const TeacherFilterState();
}

final teacherFilterProvider =
    StateNotifierProvider.autoDispose<TeacherFilterNotifier, TeacherFilterState>(
  (_) => TeacherFilterNotifier(),
);

/// Combines the raw stream with client-side filtering + sorting.
final filteredTeachersProvider = Provider.autoDispose
    .family<AsyncValue<List<TeacherEntity>>, String?>((ref, universityName) {
  final raw = ref.watch(teachersStreamProvider(universityName));
  final filter = ref.watch(teacherFilterProvider);

  return raw.whenData((teachers) {
    var list = teachers;

    // Text query
    if (filter.query.isNotEmpty) {
      final q = filter.query.toLowerCase();
      list = list.where((t) => t.name.toLowerCase().contains(q)).toList();
    }

    // Course filter
    if (filter.selectedCourse != null) {
      list = list.where((t) => t.courses.contains(filter.selectedCourse)).toList();
    }

    // Sort
    switch (filter.sortOrder) {
      case TeacherSortOrder.highestRated:
        list.sort((a, b) => b.averageRating.compareTo(a.averageRating));
      case TeacherSortOrder.lowestRated:
        list.sort((a, b) => a.averageRating.compareTo(b.averageRating));
      case TeacherSortOrder.mostReviewed:
        list.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
    }

    return list;
  });
});

// ── Add teacher ───────────────────────────────────────────────────────────────

class AddTeacherNotifier extends StateNotifier<AsyncValue<void>> {
  AddTeacherNotifier(this._repo) : super(const AsyncData(null));

  final TeachersRepository _repo;

  Future<bool> addTeacher({
    required String name,
    required String university,
    required String department,
    required String uid,
  }) async {
    state = const AsyncLoading();
    final teacher = TeacherEntity(
      id: '',
      name: name,
      universityName: university,
      department: department,
      createdByUid: uid,
    );
    final result = await _repo.addTeacher(teacher);
    return result.fold(
      (f) {
        state = AsyncError(f.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncData(null);
        return true;
      },
    );
  }
}

final addTeacherNotifierProvider =
    StateNotifierProvider.autoDispose<AddTeacherNotifier, AsyncValue<void>>((ref) {
  return AddTeacherNotifier(ref.watch(teachersRepositoryProvider));
});
