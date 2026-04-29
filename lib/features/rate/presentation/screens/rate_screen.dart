import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unirate/core/utils/extensions.dart';
import 'package:unirate/core/utils/validators.dart';
import 'package:unirate/features/auth/presentation/providers/auth_notifier.dart';
import 'package:unirate/features/profile/presentation/providers/profile_provider.dart';
import 'package:unirate/features/reviews/presentation/providers/reviews_provider.dart';
import 'package:unirate/features/teachers/domain/entities/teacher_entity.dart';
import 'package:unirate/features/teachers/presentation/providers/teachers_provider.dart';
import 'package:unirate/shared/widgets/app_avatar.dart';
import 'package:unirate/shared/widgets/app_button.dart';
import 'package:unirate/shared/widgets/app_loading.dart';
import 'package:unirate/shared/widgets/app_text_field.dart';
import 'package:unirate/shared/widgets/rating_bar_display.dart';
import 'package:unirate/shared/widgets/semester_picker.dart';

class RateScreen extends ConsumerStatefulWidget {
  const RateScreen({super.key});

  @override
  ConsumerState<RateScreen> createState() => _RateScreenState();
}

class _RateScreenState extends ConsumerState<RateScreen> {
  TeacherEntity? _selectedTeacher;
  String? _selectedCourse;
  bool _step2 = false; // false = pick professor, true = fill rating

  void _selectTeacher(TeacherEntity t) {
    setState(() {
      _selectedTeacher = t;
      _selectedCourse = t.courses.isNotEmpty ? t.courses.first : null;
      _step2 = true;
    });
  }

  void _back() => setState(() {
        _step2 = false;
        _selectedTeacher = null;
        _selectedCourse = null;
      });

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rate a Professor'),
        leading: _step2
            ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: _back)
            : null,
      ),
      body: profileAsync.when(
        loading: () => const AppLoading(),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (profile) {
          if (profile == null || !profile.hasUniversity) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.school_outlined, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    Text(
                      'Set your university first',
                      style: context.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Go to Profile and add the university you attend (or attended) to rate professors.',
                      style: context.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          if (!_step2) {
            return _ProfessorPickerStep(onSelect: _selectTeacher);
          }

          return _RatingFormStep(
            teacher: _selectedTeacher!,
            initialCourse: _selectedCourse,
            onSubmitted: () {
              setState(() {
                _step2 = false;
                _selectedTeacher = null;
                _selectedCourse = null;
              });
            },
          );
        },
      ),
    );
  }
}

// ── Step 1: Pick a professor ──────────────────────────────────────────────────

class _ProfessorPickerStep extends ConsumerStatefulWidget {
  // No universityName — shows ALL seeded professors so users can always rate
  // regardless of which university they selected in their profile.
  const _ProfessorPickerStep({required this.onSelect});
  final ValueChanged<TeacherEntity> onSelect;

  @override
  ConsumerState<_ProfessorPickerStep> createState() => _ProfessorPickerStepState();
}

class _ProfessorPickerStepState extends ConsumerState<_ProfessorPickerStep> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // null → no university filter → returns every professor in Firestore
    final teachersAsync = ref.watch(teachersStreamProvider(null));

    return Column(
      children: [
        // ── Search field (plain TextField — reliable onChanged) ───────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v.toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Search professors…',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
              filled: true,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),

        // ── Professor list ─────────────────────────────────────────────
        Expanded(
          child: teachersAsync.when(
            loading: () => const ShimmerList(count: 6, cardHeight: 90),
            error: (e, _) => Center(child: Text(e.toString())),
            data: (teachers) {
              final filtered = _query.isEmpty
                  ? teachers
                  : teachers
                      .where((t) =>
                          t.name.toLowerCase().contains(_query) ||
                          t.universityName.toLowerCase().contains(_query))
                      .toList();

              if (filtered.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.search_off, size: 48, color: Colors.grey),
                      const SizedBox(height: 12),
                      Text(
                        _query.isEmpty
                            ? 'No professors available yet.'
                            : 'No professors match "$_query".',
                        style: const TextStyle(color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: filtered.length,
                itemBuilder: (_, i) => _ProfessorPickerCard(
                  teacher: filtered[i],
                  onTap: () => widget.onSelect(filtered[i]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Step 2: Fill rating form ──────────────────────────────────────────────────

class _RatingFormStep extends ConsumerStatefulWidget {
  const _RatingFormStep({
    required this.teacher,
    required this.initialCourse,
    required this.onSubmitted,
  });
  final TeacherEntity teacher;
  final String? initialCourse;
  final VoidCallback onSubmitted;

  @override
  ConsumerState<_RatingFormStep> createState() => _RatingFormStepState();
}

class _RatingFormStepState extends ConsumerState<_RatingFormStep> {
  final _formKey = GlobalKey<FormState>();
  final _commentCtrl = TextEditingController();
  final _customCourseCtrl = TextEditingController();
  double _quality = 3;
  double _difficulty = 3;
  bool _isAnonymous = false;
  bool _useCustomCourse = false;
  late String? _selectedCourse;
  String? _semester;

  @override
  void initState() {
    super.initState();
    _selectedCourse = widget.initialCourse;
    _useCustomCourse = widget.teacher.courses.isEmpty;
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    _customCourseCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final courseName = _useCustomCourse
        ? (_customCourseCtrl.text.trim().isEmpty ? null : _customCourseCtrl.text.trim())
        : _selectedCourse;

    final success = await ref.read(addReviewNotifierProvider.notifier).submitReview(
          teacherId: widget.teacher.id,
          authorUid: user.uid,
          authorName: user.displayName ?? user.email,
          qualityRating: _quality,
          difficultyRating: _difficulty,
          comment: _commentCtrl.text.trim(),
          courseName: courseName,
          semester: _semester,
          isAnonymous: _isAnonymous,
        );

    if (success && mounted) {
      context.showSnack('Review submitted!');
      widget.onSubmitted();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addReviewNotifierProvider);
    final isLoading = state is AsyncLoading;

    ref.listen(addReviewNotifierProvider, (_, next) {
      if (next is AsyncError) context.showSnack(next.error.toString(), isError: true);
    });

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Professor header ─────────────────────────────────
            Row(
              children: [
                AppAvatar(name: widget.teacher.name, imageUrl: widget.teacher.photoUrl, radius: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.teacher.name, style: context.textTheme.titleMedium),
                      Text(
                        widget.teacher.department,
                        style: context.textTheme.bodySmall?.copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // ── Course selection ─────────────────────────────────
            if (widget.teacher.courses.isNotEmpty) ...[
              Text('Course', style: context.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ...widget.teacher.courses.map((c) => ChoiceChip(
                        label: Text(c),
                        selected: !_useCustomCourse && _selectedCourse == c,
                        onSelected: (_) => setState(() {
                          _useCustomCourse = false;
                          _selectedCourse = c;
                        }),
                      )),
                  ChoiceChip(
                    label: const Text('Other…'),
                    selected: _useCustomCourse,
                    onSelected: (_) => setState(() => _useCustomCourse = true),
                  ),
                ],
              ),
              if (_useCustomCourse) ...[
                const SizedBox(height: 8),
                AppTextField(
                  label: 'Course name',
                  controller: _customCourseCtrl,
                  prefixIcon: Icons.book_outlined,
                  textInputAction: TextInputAction.next,
                ),
              ],
              const SizedBox(height: 24),
            ] else ...[
              AppTextField(
                label: 'Course (optional)',
                controller: _customCourseCtrl,
                prefixIcon: Icons.book_outlined,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 24),
            ],

            // ── Semester ─────────────────────────────────────────
            Text('When did you take this course?', style: context.textTheme.titleSmall),
            const SizedBox(height: 8),
            SemesterPicker(
              value: _semester,
              onChanged: (s) => setState(() => _semester = s),
            ),
            const SizedBox(height: 24),

            // ── Quality rating ────────────────────────────────────
            _RatingSection(
              label: 'Quality of Teaching',
              sublabel: 'How well does this professor teach?',
              value: _quality,
              onChanged: (v) => setState(() => _quality = v),
              color: Colors.amber,
            ),
            const SizedBox(height: 24),

            // ── Difficulty rating ─────────────────────────────────
            _RatingSection(
              label: 'Difficulty',
              sublabel: 'How challenging is this professor\'s course?',
              value: _difficulty,
              onChanged: (v) => setState(() => _difficulty = v),
              color: Colors.deepOrange,
            ),
            const SizedBox(height: 24),

            // ── Comment ───────────────────────────────────────────
            AppTextField(
              label: 'Review',
              hint: 'Share your experience…',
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
    );
  }
}

class _RatingSection extends StatelessWidget {
  const _RatingSection({
    required this.label,
    required this.sublabel,
    required this.value,
    required this.onChanged,
    required this.color,
  });

  final String label;
  final String sublabel;
  final double value;
  final ValueChanged<double> onChanged;
  final Color color;

  static const _labels = ['', 'Poor', 'Below average', 'Average', 'Good', 'Excellent'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.textTheme.titleSmall),
        const SizedBox(height: 2),
        Text(sublabel, style: context.textTheme.bodySmall?.copyWith(color: Colors.grey)),
        const SizedBox(height: 10),
        Center(
          child: RatingBarInput(
            initialRating: value,
            onRatingUpdate: onChanged,
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            _labels[value.round()],
            style: context.textTheme.bodySmall?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

// ── Rich professor card (matches home screen layout) ─────────────────────────

class _ProfessorPickerCard extends StatelessWidget {
  const _ProfessorPickerCard({required this.teacher, required this.onTap});
  final TeacherEntity teacher;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AppAvatar(name: teacher.name, imageUrl: teacher.photoUrl, radius: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(teacher.name, style: context.textTheme.titleSmall),
                        Text(
                          teacher.department,
                          style: context.textTheme.bodySmall?.copyWith(color: Colors.grey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          teacher.universityName,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade400,
                            fontSize: 10,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  RatingBarDisplay(
                    rating: teacher.averageRating,
                    reviewCount: teacher.reviewCount,
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                ],
              ),
              if (teacher.courses.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final c in teacher.courses)
                      Chip(
                        label: Text(c, style: const TextStyle(fontSize: 11)),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
