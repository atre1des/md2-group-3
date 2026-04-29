import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:unirate/core/router/app_router.dart';
import 'package:unirate/core/utils/extensions.dart';
import 'package:unirate/features/reviews/presentation/providers/reviews_provider.dart';
import 'package:unirate/features/reviews/presentation/widgets/review_card.dart';
import 'package:unirate/features/teachers/domain/entities/teacher_entity.dart';
import 'package:unirate/features/teachers/domain/repositories/teachers_repository.dart';
import 'package:unirate/shared/widgets/app_avatar.dart';
import 'package:unirate/shared/widgets/app_empty.dart';
import 'package:unirate/shared/widgets/app_error.dart';
import 'package:unirate/shared/widgets/app_loading.dart';
import 'package:unirate/shared/widgets/rating_bar_display.dart';

class TeacherDetailScreen extends ConsumerWidget {
  const TeacherDetailScreen({super.key, required this.teacherId});
  final String teacherId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teacherAsync = ref.watch(_teacherDetailProvider(teacherId));
    final reviewsState = ref.watch(reviewsStreamProvider(teacherId));

    return Scaffold(
      body: teacherAsync.when(
        loading: () => const AppLoading(),
        error: (e, _) => AppError(message: e.toString()),
        data: (teacher) => CustomScrollView(
          slivers: [
            // ── Hero header ──────────────────────────────────
            SliverAppBar(
              expandedHeight: 220,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(teacher.name, style: const TextStyle(fontSize: 16)),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [context.colors.primary, context.colors.primaryContainer],
                    ),
                  ),
                  child: Center(
                    child: AppAvatar(
                      name: teacher.name,
                      imageUrl: teacher.photoUrl,
                      radius: 48,
                    ),
                  ),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.rate_review),
                  onPressed: () => context.push('${AppRoutes.teachers}/${teacher.id}/review'),
                ),
              ],
            ),

            // ── Stats ─────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(teacher.department, style: context.textTheme.titleMedium),
                    Text(teacher.universityName, style: context.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
                    const SizedBox(height: 12),
                    RatingBarDisplay(rating: teacher.averageRating, reviewCount: teacher.reviewCount, size: 24),
                    if (teacher.courses.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text('Courses', style: context.textTheme.titleSmall),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final c in teacher.courses) Chip(label: Text(c)),
                        ],
                      ),
                    ],
                    const Divider(height: 32),
                    Text('Reviews (${teacher.reviewCount})', style: context.textTheme.titleSmall),
                  ],
                ),
              ),
            ),

            // ── Reviews list (real-time stream) ───────────────
            reviewsState.when(
              loading: () => const SliverFillRemaining(child: AppLoading()),
              error: (e, _) => SliverFillRemaining(child: AppError(message: e.toString())),
              data: (reviews) {
                if (reviews.isEmpty) {
                  return const SliverFillRemaining(
                    child: AppEmpty(
                      title: 'No reviews yet',
                      subtitle: 'Be the first to leave a review!',
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  sliver: SliverList.builder(
                    itemCount: reviews.length,
                    itemBuilder: (_, i) => ReviewCard(review: reviews[i]),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Private provider scoped to the detail screen — strongly typed so that
/// `teacher.courses.map(...).toList()` is inferred as `List<Widget>`, not
/// `List<dynamic>` (which causes a runtime TypeError on Flutter web).
final _teacherDetailProvider =
    FutureProvider.autoDispose.family<TeacherEntity, String>((ref, id) async {
  final result = await ref.watch(teachersRepositoryProvider).getTeacherById(id);
  return result.fold((f) => throw Exception(f.message), (t) => t);
});
