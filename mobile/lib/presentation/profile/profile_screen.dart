import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';
import '../../core/theme/app_tokens.dart';
import '../creator/creator_dashboard_screen.dart';
import '../creator/upload_video_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => ref.read(authStateProvider.notifier).logout(),
          ),
        ],
      ),
      body: user == null
          ? const Center(child: Text('Not logged in'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: AppColors.brandGradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      user.username.isNotEmpty ? user.username[0].toUpperCase() : '?',
                      style: AppText.display.copyWith(fontSize: 38, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(user.username, style: AppText.titleL),
                  const SizedBox(height: AppSpacing.xs),
                  Text(user.email, style: AppText.caption),
                  if (user.isInstructor) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Text('INSTRUCTOR',
                          style: AppText.overline.copyWith(color: AppColors.primary)),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      _StatCard(
                        icon: Icons.local_fire_department_rounded,
                        value: '${user.learningStreak}',
                        label: 'Day streak',
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      _StatCard(
                        icon: Icons.timer_outlined,
                        value: '${(user.totalWatchTime / 3600).toStringAsFixed(1)}h',
                        label: 'Watch time',
                        color: AppColors.accentInfo,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (user.isInstructor) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const UploadVideoScreen())),
                        icon: const Icon(Icons.upload_rounded),
                        label: const Text('Upload a video'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const CreatorDashboardScreen())),
                        icon: const Icon(Icons.dashboard_outlined),
                        label: const Text('Creator Studio'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface1,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: AppSpacing.sm),
            Text(value, style: AppText.titleL.copyWith(color: color)),
            const SizedBox(height: 2),
            Text(label, style: AppText.caption),
          ],
        ),
      ),
    );
  }
}
