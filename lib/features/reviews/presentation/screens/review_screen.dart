import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:unirate/core/utils/extensions.dart';
import 'package:unirate/core/utils/validators.dart';
import 'package:unirate/features/auth/presentation/providers/auth_notifier.dart';
import 'package:unirate/features/reviews/presentation/providers/reviews_provider.dart';
import 'package:unirate/shared/widgets/app_button.dart';
import 'package:unirate/shared/widgets/app_text_field.dart';
import 'package:unirate/shared/widgets/rating_bar_display.dart';
import 'package:unirate/shared/widgets/semester_picker.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key, required this.teacherId});
  final String teacherId;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _commentCtrl = TextEditingController();
  final _courseCtrl = TextEditingController();
  double _quality = 3;
  double _difficulty = 3;
  bool _isAnonymous = false;
  String? _semester;

  @override
  void dispose() {
    _commentCtrl.dispose();
    _courseCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final success = await ref.read(addReviewNotifierProvider.notifier).submitReview(
          teacherId: widget.teacherId,
          authorUid: user.uid,
          authorName: user.displayName ?? user.email,
          qualityRating: _quality,
          difficultyRating: _difficulty,
          comment: _commentCtrl.text.trim(),
          courseName: _courseCtrl.text.trim().isEmpty ? null : _courseCtrl.text.trim(),
          semester: _semester,
          isAnonymous: _isAnonymous,
        );

    if (success && mounted) {
      context.pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review submitted!'), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addReviewNotifierProvider);
    final isLoading = state is AsyncLoading;

    ref.listen(addReviewNotifierProvider, (_, next) {
      if (next is AsyncError) context.showSnack(next.error.toString(), isError: true);
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Write a Review')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _RatingRow(
                label: 'Quality of Teaching',
                value: _quality,
                color: Colors.amber,
                onChanged: (r) => setState(() => _quality = r),
              ),
              const SizedBox(height: 20),
              _RatingRow(
                label: 'Difficulty',
                value: _difficulty,
                color: Colors.deepOrange,
                onChanged: (r) => setState(() => _difficulty = r),
              ),
              const SizedBox(height: 24),
              AppTextField(
                label: 'Course (optional)',
                controller: _courseCtrl,
                prefixIcon: Icons.book_outlined,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              SemesterPicker(
                value: _semester,
                onChanged: (s) => setState(() => _semester = s),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Review',
                hint: 'Share your experience with this professor…',
                controller: _commentCtrl,
                maxLines: 5,
                validator: (v) => Validators.minLength(v, 10, field: 'Review'),
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                value: _isAnonymous,
                onChanged: (v) => setState(() => _isAnonymous = v),
                title: const Text('Post anonymously'),
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 24),
              AppButtonFull(
                label: 'Submit Review',
                isLoading: isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({
    required this.label,
    required this.value,
    required this.color,
    required this.onChanged,
  });
  final String label;
  final double value;
  final Color color;
  final ValueChanged<double> onChanged;
  static const _labels = ['', 'Poor', 'Below avg', 'Average', 'Good', 'Excellent'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: context.textTheme.titleSmall),
            Text(
              _labels[value.round()],
              style: context.textTheme.bodySmall
                  ?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Center(child: RatingBarInput(initialRating: value, onRatingUpdate: onChanged)),
      ],
    );
  }
}

