import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';
import '../../core/theme/app_tokens.dart';
import 'upload_video_screen.dart';

class CreatorDashboardScreen extends ConsumerWidget {
  const CreatorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(creatorDashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Creator Studio'),
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_rounded),
            tooltip: 'Upload video',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const UploadVideoScreen()),
            ),
          ),
        ],
      ),
      body: dashboardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (dashboard) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _MetricCard(
                      title: 'Total Views',
                      value: dashboard.totalViews.toString(),
                      icon: Icons.visibility,
                    ),
                    const SizedBox(width: 12),
                    _MetricCard(
                      title: 'Students',
                      value: dashboard.totalStudents.toString(),
                      icon: Icons.people,
                    ),
                    const SizedBox(width: 12),
                    _MetricCard(
                      title: 'Courses',
                      value: dashboard.totalCourses.toString(),
                      icon: Icons.menu_book,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Your Courses',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                ...dashboard.courses.map((course) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.play_circle_outline),
                        ),
                        title: Text(course.title),
                        subtitle: Text(
                          '${course.totalLessons} lessons • ${course.totalViews} views',
                        ),
                        trailing: course.isPublished
                            ? const Icon(Icons.public, color: Colors.green)
                            : const Icon(Icons.lock, color: Colors.grey),
                      ),
                    )),
                if (dashboard.recentUploads.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Recent Uploads',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  ...dashboard.recentUploads.map((upload) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: _UploadStatusIcon(upload.status),
                          title: Text(
                            upload.originalVideoUrl.split('/').last,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(upload.status),
                        ),
                      )),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primary, size: 28),
              const SizedBox(height: 8),
              Text(
                value,
                style: AppText.titleL.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UploadStatusIcon extends StatelessWidget {
  final String status;
  const _UploadStatusIcon(this.status);

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;
    switch (status) {
      case 'done':
        icon = Icons.check_circle;
        color = Colors.green;
      case 'processing':
        icon = Icons.sync;
        color = Colors.orange;
      case 'failed':
        icon = Icons.error;
        color = AppColors.error;
      default:
        icon = Icons.hourglass_empty;
        color = Colors.grey;
    }
    return Icon(icon, color: color, size: 28);
  }
}
