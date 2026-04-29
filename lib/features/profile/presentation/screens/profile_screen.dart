import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:unirate/core/constants/kazakhstan_universities.dart';
import 'package:unirate/core/utils/extensions.dart';
import 'package:unirate/features/auth/presentation/providers/auth_notifier.dart';
import 'package:unirate/features/profile/domain/entities/user_profile_entity.dart';
import 'package:unirate/features/profile/presentation/providers/profile_provider.dart';
import 'package:unirate/features/reviews/presentation/providers/reviews_provider.dart';
import 'package:unirate/features/reviews/presentation/widgets/review_card.dart';
import 'package:unirate/shared/widgets/app_avatar.dart';
import 'package:unirate/shared/widgets/app_loading.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);

    return profileAsync.when(
      loading: () => const Scaffold(body: AppLoading()),
      error: (e, _) => Scaffold(body: Center(child: Text(e.toString()))),
      data: (profile) {
        if (profile == null) {
          return const Scaffold(body: Center(child: Text('Not signed in')));
        }
        return _ProfileBody(profile: profile);
      },
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.profile});
  final UserProfileEntity profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userReviewsAsync = ref.watch(userReviewsStreamProvider(profile.uid));

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _AvatarSection(profile: profile),
          const Divider(height: 1),
          _InfoSection(profile: profile),
          const Divider(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('My Reviews', style: context.textTheme.titleMedium),
          ),
          const SizedBox(height: 8),
          userReviewsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(e.toString(), style: const TextStyle(color: Colors.red)),
            ),
            data: (reviews) {
              if (reviews.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    "You haven't written any reviews yet.",
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: reviews.length,
                itemBuilder: (_, i) => ReviewCard(review: reviews[i]),
              );
            },
          ),
          const Divider(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: () => ref.read(authNotifierProvider.notifier).signOut(),
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('Sign Out', style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Avatar + name ─────────────────────────────────────────────────────────────

class _AvatarSection extends ConsumerStatefulWidget {
  const _AvatarSection({required this.profile});
  final UserProfileEntity profile;

  @override
  ConsumerState<_AvatarSection> createState() => _AvatarSectionState();
}

class _AvatarSectionState extends ConsumerState<_AvatarSection> {
  Future<void> _pickAndUpload() async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (xFile == null || !mounted) return;

    final bytes = await xFile.readAsBytes();
    final ext = xFile.name.split('.').last.toLowerCase();
    await ref.read(profileNotifierProvider.notifier).uploadPhoto(widget.profile.uid, bytes, ext);
  }

  Future<void> _editName() async {
    final ctrl = TextEditingController(text: widget.profile.displayName);
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Name'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Display name'),
          onSubmitted: (v) => Navigator.pop(context, v.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, ctrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (result != null && result.isNotEmpty && result != widget.profile.displayName) {
      await ref.read(profileNotifierProvider.notifier).updateDisplayName(widget.profile.uid, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(profileNotifierProvider) is AsyncLoading;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              AppAvatar(
                name: widget.profile.displayName.isEmpty
                    ? widget.profile.email
                    : widget.profile.displayName,
                imageUrl: widget.profile.photoUrl,
                radius: 48,
              ),
              GestureDetector(
                onTap: isLoading ? null : _pickAndUpload,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 2),
                  ),
                  child: isLoading
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: _editName,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.profile.displayName.isEmpty ? 'Add your name' : widget.profile.displayName,
                  style: context.textTheme.titleLarge,
                ),
                const SizedBox(width: 6),
                Icon(Icons.edit, size: 16, color: context.colors.outline),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.profile.email,
            style: context.textTheme.bodySmall?.copyWith(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// ── Info tiles ────────────────────────────────────────────────────────────────

/// Value returned by the university picker sheet.
class _UniversitySelection {
  const _UniversitySelection({
    required this.universityName,
    required this.isGraduated,
    required this.enrollmentYear,
  });
  final String? universityName; // null = cleared
  final bool isGraduated;
  final int? enrollmentYear;
}

class _InfoSection extends ConsumerStatefulWidget {
  const _InfoSection({required this.profile});
  final UserProfileEntity profile;

  @override
  ConsumerState<_InfoSection> createState() => _InfoSectionState();
}

class _InfoSectionState extends ConsumerState<_InfoSection> {
  Future<void> _openUniversitySheet() async {
    final p = widget.profile;
    final result = await showModalBottomSheet<_UniversitySelection>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _UniversityPickerSheet(
        initialName: p.universityName,
        initialYear: p.enrollmentYear,
        initialGraduated: p.isGraduated,
      ),
    );
    if (result == null) return;
    await ref.read(profileNotifierProvider.notifier).updateUniversity(
          p.uid,
          universityName: result.universityName,
          isGraduated: result.isGraduated,
          enrollmentYear: result.enrollmentYear,
        );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;

    String uniSubtitle = p.universityName ?? 'Not set';
    if (p.universityName != null && p.enrollmentYear != null) {
      uniSubtitle += ' · Enrolled ${p.enrollmentYear}';
    }
    if (p.isGraduated) uniSubtitle += ' (Alumnus)';

    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.school_outlined),
          title: const Text('University'),
          subtitle: Text(uniSubtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: _openUniversitySheet,
        ),
      ],
    );
  }
}

// ── University picker sheet ───────────────────────────────────────────────────

class _UniversityPickerSheet extends StatefulWidget {
  const _UniversityPickerSheet({
    this.initialName,
    this.initialYear,
    this.initialGraduated = false,
  });
  final String? initialName;
  final int? initialYear;
  final bool initialGraduated;

  @override
  State<_UniversityPickerSheet> createState() => _UniversityPickerSheetState();
}

class _UniversityPickerSheetState extends State<_UniversityPickerSheet> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String? _selectedName;
  int? _selectedYear;
  bool _isGraduated = false;

  static final int _currentYear = DateTime.now().year;
  static final List<int> _years =
      List.generate(_currentYear - 1989, (i) => _currentYear - i);

  /// All unique university names from the local KZ list, sorted A-Z.
  static final List<String> _allNames =
      kKazakhstanUniversitiesRaw.map((u) => u.name).toList()..sort();

  @override
  void initState() {
    super.initState();
    _selectedName = widget.initialName;
    _selectedYear = widget.initialYear;
    _isGraduated = widget.initialGraduated;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<String> get _filtered {
    if (_query.isEmpty) return _allNames;
    return _allNames
        .where((n) => n.toLowerCase().contains(_query))
        .toList();
  }

  void _save() {
    Navigator.pop(
      context,
      _UniversitySelection(
        universityName: _selectedName?.isEmpty == true ? null : _selectedName,
        isGraduated: _isGraduated,
        enrollmentYear: _selectedYear,
      ),
    );
  }

  void _clear() {
    Navigator.pop(
      context,
      const _UniversitySelection(
        universityName: null,
        isGraduated: false,
        enrollmentYear: null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.sizeOf(context).height;
    final filtered = _filtered;

    return SizedBox(
      height: screenH * 0.85,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Header ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Select University',
                    style: context.textTheme.titleMedium,
                  ),
                ),
                TextButton(onPressed: _clear, child: const Text('Clear')),
              ],
            ),
          ),

          // ── Search field ────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchCtrl,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Search universities…',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
            ),
          ),

          // ── Selected indicator ──────────────────────────────────
          if (_selectedName != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: context.colors.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _selectedName!,
                      style: context.textTheme.bodySmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),

          // ── University list ─────────────────────────────────────
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('No universities found'))
                : ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final name = filtered[i];
                      final city = kKazakhstanUniversitiesRaw
                          .firstWhere((u) => u.name == name)
                          .city;
                      return ListTile(
                        leading: Radio<String>(
                          value: name,
                          groupValue: _selectedName,
                          onChanged: (v) =>
                              setState(() => _selectedName = v),
                        ),
                        title: Text(name, style: context.textTheme.bodyMedium),
                        subtitle: Text(city,
                            style: context.textTheme.bodySmall
                                ?.copyWith(color: Colors.grey)),
                        onTap: () => setState(() => _selectedName = name),
                        selected: _selectedName == name,
                      );
                    },
                  ),
          ),

          const Divider(height: 1),

          // ── Enrollment year + graduated ─────────────────────────
          Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 12,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<int>(
                  value: _selectedYear,
                  decoration: const InputDecoration(
                    labelText: 'Enrollment year',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    const DropdownMenuItem<int>(
                      value: null,
                      child: Text('— not set —'),
                    ),
                    ..._years.map(
                      (y) => DropdownMenuItem(value: y, child: Text('$y')),
                    ),
                  ],
                  onChanged: (v) => setState(() => _selectedYear = v),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  value: _isGraduated,
                  onChanged: (v) => setState(() => _isGraduated = v),
                  title: const Text('I have graduated (alumnus)'),
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 4),
                FilledButton(
                  onPressed: _save,
                  child: const Text('Save'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
