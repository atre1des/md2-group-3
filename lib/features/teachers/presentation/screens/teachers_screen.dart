import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:unirate/core/router/app_router.dart';
import 'package:unirate/core/utils/extensions.dart';
import 'package:unirate/features/teachers/domain/entities/teacher_entity.dart';
import 'package:unirate/features/teachers/presentation/providers/teachers_provider.dart';
import 'package:unirate/shared/widgets/animated_fade_slide.dart';
import 'package:unirate/shared/widgets/app_avatar.dart';
import 'package:unirate/shared/widgets/app_empty.dart';
import 'package:unirate/shared/widgets/app_error.dart';
import 'package:unirate/shared/widgets/app_loading.dart';
import 'package:unirate/shared/widgets/rating_bar_display.dart';

class TeachersScreen extends ConsumerStatefulWidget {
  const TeachersScreen({super.key, this.universityName});
  final String? universityName;

  @override
  ConsumerState<TeachersScreen> createState() => _TeachersScreenState();
}

class _TeachersScreenState extends ConsumerState<TeachersScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(teacherFilterProvider);
    final filteredAsync = ref.watch(filteredTeachersProvider(widget.universityName));
    // Raw stream used only to extract all available courses for the filter chips
    final rawAsync = ref.watch(teachersStreamProvider(widget.universityName));

    final rawTeachers = rawAsync.valueOrNull ?? [];
    final allCourses = rawTeachers.expand((t) => t.courses).toSet().toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.universityName != null ? '${widget.universityName}\nProfessors' : 'Professors',
        ),
        actions: [
          PopupMenuButton<TeacherSortOrder>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort',
            initialValue: filter.sortOrder,
            onSelected: (o) => ref.read(teacherFilterProvider.notifier).setSortOrder(o),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: TeacherSortOrder.highestRated,
                child: Text('Highest rated'),
              ),
              PopupMenuItem(
                value: TeacherSortOrder.lowestRated,
                child: Text('Lowest rated'),
              ),
              PopupMenuItem(
                value: TeacherSortOrder.mostReviewed,
                child: Text('Most reviewed'),
              ),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SearchBar(
              controller: _searchCtrl,
              hintText: 'Search professors…',
              leading: const Icon(Icons.search),
              trailing: [
                if (filter.query.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchCtrl.clear();
                      ref.read(teacherFilterProvider.notifier).setQuery('');
                    },
                  ),
              ],
              onChanged: (v) => ref.read(teacherFilterProvider.notifier).setQuery(v),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Course filter chips
          if (allCourses.isNotEmpty)
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                children: [
                  if (filter.selectedCourse != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ActionChip(
                        label: const Text('Clear'),
                        avatar: const Icon(Icons.close, size: 16),
                        onPressed: () =>
                            ref.read(teacherFilterProvider.notifier).setCourse(null),
                      ),
                    ),
                  ...allCourses.map((c) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          label: Text(c),
                          selected: filter.selectedCourse == c,
                          onSelected: (_) => ref
                              .read(teacherFilterProvider.notifier)
                              .setCourse(filter.selectedCourse == c ? null : c),
                        ),
                      )),
                ],
              ),
            ),

          // Teacher list
          Expanded(
            child: filteredAsync.when(
              loading: () => const ShimmerList(count: 6, cardHeight: 90),
              error: (e, _) => AppError(
                message: e.toString(),
                onRetry: () => ref.invalidate(teachersStreamProvider(widget.universityName)),
              ),
              data: (teachers) {
                if (teachers.isEmpty) {
                  if (!filter.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.search_off, size: 48, color: Colors.grey),
                          const SizedBox(height: 12),
                          const Text('No professors match your filters.'),
                          TextButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              ref.read(teacherFilterProvider.notifier).clearAll();
                            },
                            child: const Text('Clear filters'),
                          ),
                        ],
                      ),
                    );
                  }
                  return const AppEmpty(
                    title: 'No professors yet',
                    subtitle: 'Professors will appear here once they have been added.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: teachers.length,
                  itemBuilder: (context, i) => AnimatedFadeSlide(
                    delay: Duration(milliseconds: i * 40),
                    child: _TeacherCard(teacher: teachers[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TeacherCard extends StatelessWidget {
  const _TeacherCard({required this.teacher});
  final TeacherEntity teacher;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('${AppRoutes.teachers}/${teacher.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              AppAvatar(name: teacher.name, imageUrl: teacher.photoUrl, radius: 28),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(teacher.name, style: context.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      teacher.department,
                      style: context.textTheme.bodySmall?.copyWith(color: Colors.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (teacher.courses.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        runSpacing: 2,
                        children: [
                          for (final c in teacher.courses.take(3))
                            Chip(
                              label: Text(c, style: const TextStyle(fontSize: 11)),
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 6),
                    RatingBarDisplay(
                      rating: teacher.averageRating,
                      reviewCount: teacher.reviewCount,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
