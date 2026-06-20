import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/error_handler.dart';
import '../../core/theme/app_tokens.dart';
import '../providers/providers.dart';
import '../common/widgets/app_button.dart';
import '../common/widgets/state_views.dart';
import '../feed/course_reels_screen.dart';

class UploadVideoScreen extends ConsumerStatefulWidget {
  const UploadVideoScreen({super.key});

  @override
  ConsumerState<UploadVideoScreen> createState() => _UploadVideoScreenState();
}

class _UploadVideoScreenState extends ConsumerState<UploadVideoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _urlCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();

  String? _courseId;
  String _strategy = 'time-based';
  double _clipSeconds = 120;

  bool _submitting = false;
  String? _jobId;
  String _jobStatus = '';
  Timer? _poll;

  @override
  void dispose() {
    _urlCtrl.dispose();
    _durationCtrl.dispose();
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _courseId == null) {
      if (_courseId == null) {
        showError(context, 'Please pick a course.');
      }
      return;
    }
    setState(() {
      _submitting = true;
      _jobStatus = 'pending';
    });
    try {
      final res = await ref.read(remoteDataSourceProvider).uploadVideo(
            courseId: _courseId!,
            videoUrl: _urlCtrl.text.trim(),
            duration: double.tryParse(_durationCtrl.text.trim()) ?? 0,
            splitStrategy: _strategy,
            targetClipDuration: _clipSeconds.round(),
          );
      _jobId = res['id'] as String?;
      _jobStatus = res['status'] as String? ?? 'processing';
      setState(() {});
      _startPolling();
    } catch (e) {
      if (mounted) {
        setState(() => _submitting = false);
        showError(context, e);
      }
    }
  }

  void _startPolling() {
    if (_jobId == null) return;
    _poll = Timer.periodic(const Duration(milliseconds: 2500), (t) async {
      try {
        final job = await ref.read(remoteDataSourceProvider).getUploadJob(_jobId!);
        final status = job['status'] as String? ?? '';
        if (!mounted) return;
        setState(() => _jobStatus = status);
        if (status == 'done' || status == 'failed') {
          t.cancel();
          setState(() => _submitting = false);
        }
      } catch (_) {/* keep polling */}
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = ref.watch(creatorDashboardProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Upload Video')),
      body: dashboard.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) =>
            ErrorStateView(message: '$e', onRetry: () => ref.invalidate(creatorDashboardProvider)),
        data: (d) {
          if (d.courses.isEmpty) {
            return const EmptyState(
              icon: Icons.video_call_outlined,
              title: 'No courses to upload to',
              subtitle: 'Create a course first, then upload a video to auto-split it.',
            );
          }
          _courseId ??= d.courses.first.id;

          if (_jobId != null) return _StatusView(status: _jobStatus, onDone: _onDone);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Course'),
                  DropdownButtonFormField<String>(
                    initialValue: _courseId,
                    dropdownColor: AppColors.surface2,
                    items: d.courses
                        .map((c) => DropdownMenuItem(value: c.id, child: Text(c.title)))
                        .toList(),
                    onChanged: (v) => setState(() => _courseId = v),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _label('Video URL'),
                  TextFormField(
                    controller: _urlCtrl,
                    decoration: const InputDecoration(hintText: 'https://res.cloudinary.com/…'),
                    validator: (v) {
                      final s = v?.trim() ?? '';
                      if (s.isEmpty) return 'Required';
                      final uri = Uri.tryParse(s);
                      if (uri == null || !uri.isAbsolute) return 'Enter a valid URL';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _label('Original duration (seconds)'),
                  TextFormField(
                    controller: _durationCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: 'e.g. 3600'),
                    validator: (v) {
                      final d = double.tryParse(v?.trim() ?? '');
                      if (d == null || d <= 0) return 'Enter a positive number';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _label('Reel length: ${_clipSeconds.round()}s'),
                  Slider(
                    value: _clipSeconds,
                    min: 30,
                    max: 180,
                    divisions: 15,
                    activeColor: AppColors.primary,
                    label: '${_clipSeconds.round()}s',
                    onChanged: (v) => setState(() => _clipSeconds = v),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _label('Split strategy'),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: ['time-based', 'scene-based', 'hybrid'].map((s) {
                      return ChoiceChip(
                        label: Text(s),
                        selected: _strategy == s,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _strategy = s),
                        labelStyle: AppText.caption.copyWith(
                          color: _strategy == s ? AppColors.primary : AppColors.textSecondary,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryButton(
                    label: 'Upload & Auto-Split',
                    icon: Icons.auto_awesome_rounded,
                    loading: _submitting,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _onDone() {
    final id = _courseId;
    ref.invalidate(creatorDashboardProvider);
    if (id != null) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => CourseReelsScreen(courseId: id),
      ));
    } else {
      Navigator.of(context).pop();
    }
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Text(text, style: AppText.caption),
      );
}

class _StatusView extends StatelessWidget {
  final String status;
  final VoidCallback onDone;
  const _StatusView({required this.status, required this.onDone});

  @override
  Widget build(BuildContext context) {
    final done = status == 'done';
    final failed = status == 'failed';
    final (icon, color, msg) = failed
        ? (Icons.error_rounded, AppColors.error, 'Split failed')
        : done
            ? (Icons.check_circle_rounded, AppColors.success, 'Reels are ready!')
            : (Icons.sync_rounded, AppColors.warning, 'Splitting into reels…');

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!done && !failed)
              const CircularProgressIndicator(color: AppColors.warning)
            else
              Icon(icon, color: color, size: 56),
            const SizedBox(height: AppSpacing.lg),
            Text(msg, style: AppText.titleM),
            const SizedBox(height: AppSpacing.sm),
            Text('Status: $status', style: AppText.caption),
            const SizedBox(height: AppSpacing.xl),
            if (done)
              PrimaryButton(label: 'View course reels', onPressed: onDone, icon: Icons.play_arrow_rounded),
            if (failed)
              OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Back')),
          ],
        ),
      ),
    );
  }
}
