import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:unirate/core/theme/app_colors.dart';
import 'package:unirate/core/utils/extensions.dart';

/// Read‑only star rating display.
class RatingBarDisplay extends StatelessWidget {
  const RatingBarDisplay({
    super.key,
    required this.rating,
    this.reviewCount,
    this.size = 18,
    this.showLabel = true,
  });

  final double rating;
  final int? reviewCount;
  final double size;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        RatingBarIndicator(
          rating: rating,
          itemSize: size,
          itemBuilder: (_, __) => const Icon(Icons.star, color: AppColors.starFilled),
          unratedColor: AppColors.starEmpty,
        ),
        if (showLabel) ...[
          const SizedBox(width: 6),
          Text(
            rating.ratingString,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (reviewCount != null) ...[
            const SizedBox(width: 4),
            Text(
              '($reviewCount)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
          ],
        ],
      ],
    );
  }
}

/// Interactive star picker used in the review form.
class RatingBarInput extends StatelessWidget {
  const RatingBarInput({
    super.key,
    required this.onRatingUpdate,
    this.initialRating = 0,
    this.size = 36,
  });

  final ValueChanged<double> onRatingUpdate;
  final double initialRating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return RatingBar.builder(
      initialRating: initialRating,
      minRating: 1,
      itemSize: size,
      glow: false,
      itemBuilder: (_, __) => const Icon(Icons.star, color: AppColors.starFilled),
      unratedColor: AppColors.starEmpty,
      onRatingUpdate: onRatingUpdate,
    );
  }
}
