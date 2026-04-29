import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:unirate/core/constants/country_list.dart';
import 'package:unirate/core/router/app_router.dart';
import 'package:unirate/core/theme/app_colors.dart';
import 'package:unirate/core/utils/extensions.dart';
import 'package:unirate/features/map/presentation/providers/map_provider.dart';
import 'package:unirate/features/profile/presentation/providers/profile_provider.dart';
import 'package:unirate/features/teachers/domain/entities/teacher_entity.dart';
import 'package:unirate/features/teachers/presentation/providers/teachers_provider.dart';
import 'package:unirate/features/universities/domain/entities/university_entity.dart';
import 'package:unirate/features/universities/presentation/providers/universities_provider.dart';
import 'package:unirate/shared/widgets/animated_fade_slide.dart';
import 'package:unirate/shared/widgets/app_empty.dart';
import 'package:unirate/shared/widgets/app_error.dart';
import 'package:unirate/shared/widgets/app_loading.dart';
import 'package:unirate/shared/widgets/rating_bar_display.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final myUniversity = profile?.universityName;

    // If the user has set a university, show professors mode
    if (myUniversity != null && myUniversity.isNotEmpty) {
      return _MyUniversityView(universityName: myUniversity);
    }

    // Otherwise show the university browser
    return _UniversityBrowserView(searchCtrl: _searchCtrl);
  }
}

// ── Mode 1: User has a university → show its professors ──────────────────────

class _MyUniversityView extends ConsumerWidget {
  const _MyUniversityView({required this.universityName});
  final String universityName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teachersState = ref.watch(teachersStreamProvider(universityName));

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text('Home', style: TextStyle(fontSize: 18)),
            Text(universityName,
                style: context.textTheme.bodySmall?.copyWith(color: Colors.grey),
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
      body: teachersState.when(
        loading: () => const ShimmerList(count: 6, cardHeight: 90),
        error: (e, _) => AppError(message: e.toString(), onRetry: () => ref.invalidate(teachersStreamProvider(universityName))),
        data: (teachers) {
          if (teachers.isEmpty) {
            return const AppEmpty(
              title: 'No professors yet',
              subtitle: 'Professors for your university will appear here once they have been added.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            itemCount: teachers.length,
            itemBuilder: (_, i) => AnimatedFadeSlide(
              delay: Duration(milliseconds: i * 35),
              child: _ProfessorHomeCard(teacher: teachers[i]),
            ),
          );
        },
      ),
    );
  }
}

class _ProfessorHomeCard extends StatelessWidget {
  const _ProfessorHomeCard({required this.teacher});
  final TeacherEntity teacher;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('${AppRoutes.teachers}/${teacher.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: context.colors.primaryContainer,
                    child: Text(teacher.name[0], style: TextStyle(color: context.colors.onPrimaryContainer)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(teacher.name, style: context.textTheme.titleSmall),
                        Text(teacher.department, style: context.textTheme.bodySmall?.copyWith(color: Colors.grey)),
                      ],
                    ),
                  ),
                  RatingBarDisplay(rating: teacher.averageRating, reviewCount: teacher.reviewCount),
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

// ── Mode 2: No university set → university browser ────────────────────────────

class _UniversityBrowserView extends ConsumerWidget {
  const _UniversityBrowserView({required this.searchCtrl});
  final TextEditingController searchCtrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(universityFilterProvider);
    final uniState = ref.watch(universitiesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          // Sort toggle
          PopupMenuButton<UniversitySortOrder>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort',
            onSelected: (order) => ref.read(universityFilterProvider.notifier).setSortOrder(order),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: UniversitySortOrder.nameAsc,
                child: Row(children: [
                  Icon(Icons.arrow_upward, size: 16,
                      color: filter.sortOrder == UniversitySortOrder.nameAsc ? AppColors.primary : null),
                  const SizedBox(width: 8),
                  const Text('A → Z'),
                ]),
              ),
              PopupMenuItem(
                value: UniversitySortOrder.nameDesc,
                child: Row(children: [
                  Icon(Icons.arrow_downward, size: 16,
                      color: filter.sortOrder == UniversitySortOrder.nameDesc ? AppColors.primary : null),
                  const SizedBox(width: 8),
                  const Text('Z → A'),
                ]),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Search bar ───────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SearchBar(
              controller: searchCtrl,
              hintText: 'Search universities by name…',
              leading: const Icon(Icons.search),
              onChanged: (q) {
                ref.read(universityFilterProvider.notifier).setQuery(q);
              },
              trailing: [
                if (searchCtrl.text.isNotEmpty || filter.country != null)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      searchCtrl.clear();
                      ref.read(universityFilterProvider.notifier).clearAll();
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // ── Filter chips row ─────────────────────────────
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                // Country filter chip
                ActionChip(
                  avatar: Icon(Icons.flag_outlined,
                      size: 16,
                      color: filter.country != null ? AppColors.primary : null),
                  label: Text(
                    filter.country ?? 'Country',
                    style: TextStyle(
                      color: filter.country != null ? AppColors.primary : null,
                      fontWeight: filter.country != null ? FontWeight.w600 : null,
                    ),
                  ),
                  backgroundColor: filter.country != null ? AppColors.primary.withOpacity(0.1) : null,
                  onPressed: () => _showCountryPicker(context, ref),
                ),
                const SizedBox(width: 8),

                // Nearest universities chip
                ActionChip(
                  avatar: Icon(Icons.near_me_outlined,
                      size: 16,
                      color: filter.showNearest ? AppColors.secondary : null),
                  label: Text(
                    'Nearest',
                    style: TextStyle(
                      color: filter.showNearest ? AppColors.secondary : null,
                      fontWeight: filter.showNearest ? FontWeight.w600 : null,
                    ),
                  ),
                  backgroundColor: filter.showNearest ? AppColors.secondary.withOpacity(0.1) : null,
                  onPressed: () async {
                    final pos = await ref.read(deviceLocationProvider.future);
                    if (pos == null) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Could not get location. Check permissions.')),
                        );
                      }
                      return;
                    }
                    final country = await ref.read(deviceCountryProvider.future);
                    if (country != null) {
                      ref.read(universityFilterProvider.notifier).setShowNearest(country);
                      searchCtrl.clear();
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // ── Results ──────────────────────────────────────
          Expanded(
            child: filter.isEmpty
                ? const AppEmpty(
                    title: 'Discover Universities',
                    subtitle: 'Search by name, pick a country, or tap "Nearest" to find universities near you.',
                  )
                : uniState.when(
                    loading: () => const ShimmerList(count: 8),
                    error: (e, _) => AppError(
                      message: e.toString(),
                      onRetry: () => ref.invalidate(universitiesProvider),
                    ),
                    data: (list) {
                      if (list.isEmpty) {
                        return AppEmpty(
                          title: 'No universities found',
                          subtitle: 'Try a different search term or country.',
                          action: () {
                            searchCtrl.clear();
                            ref.read(universityFilterProvider.notifier).clearAll();
                          },
                          actionLabel: 'Clear filters',
                        );
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        itemCount: list.length,
                        itemBuilder: (_, i) => AnimatedFadeSlide(
                          delay: Duration(milliseconds: i * 20),
                          child: _UniversityCard(university: list[i]),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showCountryPicker(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CountryPickerSheet(
        onSelected: (country) {
          ref.read(universityFilterProvider.notifier).setCountry(country);
          searchCtrl.clear();
        },
      ),
    );
  }
}

class _UniversityCard extends StatelessWidget {
  const _UniversityCard({required this.university});
  final UniversityEntity university;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: context.colors.primaryContainer,
          child: Text(
            university.alphaTwoCode,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: context.colors.onPrimaryContainer),
          ),
        ),
        title: Text(university.name, style: context.textTheme.titleSmall),
        subtitle: Text(
          '${university.country}${university.stateProvince != null ? ' · ${university.stateProvince}' : ''}',
          style: context.textTheme.bodySmall,
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
        onTap: () => context.push('${AppRoutes.teachers}?university=${Uri.encodeComponent(university.name)}'),
      ),
    );
  }
}

// ── Country picker sheet ──────────────────────────────────────────────────────

class _CountryPickerSheet extends StatefulWidget {
  const _CountryPickerSheet({required this.onSelected});
  final ValueChanged<String?> onSelected;

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  final _ctrl = TextEditingController();
  List<String> _filtered = kCountries;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: 'Type a country name…',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (q) => setState(() {
                      _filtered = kCountries
                          .where((c) => c.toLowerCase().contains(q.toLowerCase()))
                          .toList();
                    }),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () {
                    widget.onSelected(null); // clear filter
                    Navigator.pop(context);
                  },
                  child: const Text('Clear'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _filtered.length,
              itemBuilder: (_, i) => ListTile(
                title: Text(_filtered[i]),
                onTap: () {
                  widget.onSelected(_filtered[i]);
                  Navigator.pop(context);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
