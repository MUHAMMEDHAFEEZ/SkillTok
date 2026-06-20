import math
from celery import shared_task
from creator.models import VideoUploadJob


def _fmt_ts(seconds):
    """Format seconds as mm:ss for human-readable descriptions."""
    seconds = int(seconds)
    return f"{seconds // 60:02d}:{seconds % 60:02d}"


def _segment_title(course_title, part_no):
    """Per-segment title that clearly matches the reel, e.g. 'System Design · Part 3'."""
    return f"{course_title} · Part {part_no}"


def _cloudinary_frame(video_url, at_seconds):
    """Best-effort Cloudinary frame thumbnail for a clip; None if not Cloudinary."""
    if "res.cloudinary.com" not in video_url or "/video/upload/" not in video_url:
        return None
    base, ext = video_url.rsplit(".", 1) if "." in video_url else (video_url, "mp4")
    head, tail = base.split("/video/upload/", 1)
    return f"{head}/video/upload/so_{int(at_seconds)}/{tail}.jpg"


@shared_task(bind=True, max_retries=3)
def process_video_split(self, upload_job_id):
    """Split one source video into virtual segment lessons.

    Virtual = each Lesson points at the SAME original video_url and is clipped
    at runtime via start_offset/end_offset (the player seeks + the media proxy
    serves byte ranges). No ffmpeg, no per-clip uploads.
    """
    from courses.models import Lesson, Module

    try:
        job = VideoUploadJob.objects.get(id=upload_job_id)
    except VideoUploadJob.DoesNotExist:
        return {"error": "Upload job not found"}

    job.status = "processing"
    job.save(update_fields=["status"])

    try:
        duration = job.original_video_duration or 300.0
        clip = job.target_clip_duration or 120
        num_clips = max(1, math.ceil(duration / clip))
        if num_clips > 50:
            num_clips = 50
            clip = duration / 50  # retile so the last segment reaches `duration`

        module = job.module
        if not module:
            module = Module.objects.filter(course=job.course).first()
            if not module:
                module = Module.objects.create(
                    course=job.course,
                    title=f"{job.course.title} — Lessons",
                    description="Auto-generated module from video splitting",
                    order=0,
                )

        existing_count = Lesson.objects.filter(module=module).count()

        lessons_created = []
        created = 0
        for i in range(num_clips):
            start_time = round(i * clip, 2)
            end_time = round(min((i + 1) * clip, duration), 2)
            if end_time - start_time < 1:  # skip a sub-second trailing sliver
                continue

            part_no = existing_count + created + 1
            lesson = Lesson.objects.create(
                module=module,
                title=_segment_title(job.course.title, part_no),
                description=f"Part {part_no} · {_fmt_ts(start_time)}–{_fmt_ts(end_time)}",
                video_url=job.original_video_url,          # same source for every clip
                thumbnail_url=_cloudinary_frame(job.original_video_url, start_time),
                duration=round(end_time - start_time, 1),
                order_index=existing_count + created,
                auto_generated=True,
                start_offset=start_time,
                end_offset=end_time,
                ai_tags=["auto-split", f"segment-{part_no}", job.split_strategy],
            )
            lessons_created.append(str(lesson.id))
            created += 1

        job.status = "done"
        job.save(update_fields=["status"])

        return {
            "status": "done",
            "lessons_created": lessons_created,
            "total_clips": created,
        }

    except Exception as e:
        job.status = "failed"
        job.error_message = str(e)
        job.save(update_fields=["status", "error_message"])

        # Under eager/synchronous execution (no broker) self.retry raises instead
        # of rescheduling; swallow it so direct callers get a clean result dict.
        try:
            self.retry(countdown=60 * 5)
        except Exception:
            pass

        return {"status": "failed", "error": str(e)}


@shared_task
def generate_lesson_tags(lesson_id):
    from courses.models import Lesson
    try:
        lesson = Lesson.objects.get(id=lesson_id)
        existing_tags = list(lesson.ai_tags) if lesson.ai_tags else []

        suggested_tags = [
            "educational",
            lesson.module.course.category.lower() if lesson.module.course.category else "general",
        ]

        if lesson.duration < 60:
            suggested_tags.append("micro-lesson")
        elif lesson.duration < 180:
            suggested_tags.append("short-lesson")
        else:
            suggested_tags.append("standard-lesson")

        if lesson.auto_generated:
            suggested_tags.append("ai-generated")

        lesson.ai_tags = list(set(existing_tags + suggested_tags))
        lesson.save(update_fields=["ai_tags"])

        return {"lesson_id": str(lesson_id), "tags": lesson.ai_tags}
    except Lesson.DoesNotExist:
        return {"error": "Lesson not found"}
