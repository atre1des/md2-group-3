import 'package:flutter/material.dart';
import 'package:unirate/core/utils/extensions.dart';
import 'package:unirate/features/reviews/domain/entities/review_entity.dart';
import 'package:unirate/shared/widgets/app_avatar.dart';
import 'package:unirate/shared/widgets/rating_bar_display.dart';

class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review});
  final ReviewEntity review;

  @override
  Widget build(BuildContext context) {
    final displayName = review.isAnonymous ? 'Anonymous' : review.authorName;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Author row ──────────────────────────────────────────
            Row(
              children: [
                AppAvatar(name: displayName, radius: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(displayName, style: context.textTheme.labelLarge),
                      Text(
                        review.createdAt.timeAgo,
                        style: context.textTheme.bodySmall?.copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (review.courseName != null || review.semester != null) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: [
                  if (review.courseName != null)
                    Chip(
                      label: Text(review.courseName!),
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                  if (review.semester != null)
                    Chip(
                      avatar: const Icon(Icons.calendar_today, size: 14),
                      label: Text(review.semester!),
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],

            const SizedBox(height: 10),

            // ── Dual ratings ────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _RatingLabel(
                    label: 'Quality',
                    rating: review.qualityRating,
                    color: Colors.amber,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _RatingLabel(
                    label: 'Difficulty',
                    rating: review.difficultyRating,
                    color: Colors.deepOrange,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Text(review.comment, style: context.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _RatingLabel extends StatelessWidget {
  const _RatingLabel({required this.label, required this.rating, required this.color});
  final String label;
  final double rating;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(color: Colors.grey),
        ),
        const SizedBox(height: 2),
        RatingBarDisplay(rating: rating, size: 16, showLabel: true),
      ],
    );
  }
}
