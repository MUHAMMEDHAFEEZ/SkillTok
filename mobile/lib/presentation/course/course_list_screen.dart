import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_tokens.dart';
import '../../data/models/course_model.dart';
import '../providers/providers.dart';
import '../common/widgets/network_thumbnail.dart';
import '../common/widgets/shimmer_box.dart';
import '../common/widgets/state_views.dart';
import '../feed/course_reels_screen.dart';

final allCoursesProvider = FutureProvider.autoDispose<List<CourseModel>>((ref) async {
  final ds = ref.read(remoteDataSourceProvider);
  return ds.getAllCourses();
});

class CourseListScreen extends ConsumerStatefulWidget {
  const CourseListScreen({super.key});

  @override
  ConsumerState<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends ConsumerState<CourseListScreen> {
  String _query = '';
  String _category = 'All';

  List<CourseModel> _filter(List<CourseModel> courses) {
    return courses.where((c) {
      final matchesCat = _category == 'All' || c.category == _category;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          c.title.toLowerCase().contains(q) ||
          c.instructorName.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final coursesAsync = ref.watch(allCoursesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Browse')),
      body: coursesAsync.when(
        loading: () => const ShimmerList(),
        error: (e, _) =>
            ErrorStateView(message: '$e', onRetry: () => ref.invalidate(allCoursesProvider)),
        data: (courses) {
          final categories = <String>{
            'All',
            ...courses.map((c) => c.category).where((c) => c.isNotEmpty),
          }.toList();
          final filtered = _filter(courses);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'Search courses or instructors',
                    prefixIcon: Icon(Icons.search_rounded, color: AppColors.textTertiary),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (_, i) {
                    final cat = categories[i];
                    final selected = cat == _category;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      onSelected: (_) => setState(() => _category = cat),
                      showCheckmark: false,
                      labelStyle: AppText.caption.copyWith(
                        color: selected ? AppColors.primary : AppColors.textSecondary,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: filtered.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No courses found',
                        subtitle: 'Try a different search or category.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxl),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                        itemBuilder: (_, i) => _CourseCard(course: filtered[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final CourseModel course;
  const _CourseCard({required this.course});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => CourseReelsScreen(courseId: course.id, courseTitle: course.title),
      )),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface1,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: AppColors.border),
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            SizedBox(
              width: 104,
              height: 64,
              child: NetworkThumbnail(url: course.thumbnail, seedText: course.id, radius: AppRadii.md),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(course.title,
                      style: AppText.titleM, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(course.instructorName, style: AppText.caption),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _MetaChip(text: '${course.lessonCount} reels'),
                      if (course.category.isNotEmpty) ...[
                        const SizedBox(width: AppSpacing.sm),
                        _MetaChip(text: course.category),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.play_circle_fill_rounded, color: AppColors.primary, size: 30),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final String text;
  const _MetaChip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Text(text, style: AppText.overline.copyWith(color: AppColors.textSecondary)),
    );
  }
}
