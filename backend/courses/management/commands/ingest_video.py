"""Ingest a video and auto-split it into reel lessons.

Usage:
  python manage.py ingest_video <file-or-url> --course "System Design" \
      --instructor instructor@skilltok.io --duration 3600 --clip-seconds 180 --featured

For a local file, if Cloudinary credentials are configured the file is uploaded
and its real duration is used; otherwise pass --duration and a reachable URL.
The split runs synchronously (no Celery/Redis required).
"""
import os

from django.conf import settings
from django.contrib.auth import get_user_model
from django.core.management.base import BaseCommand, CommandError

from courses.models import Course, Module, Lesson
from creator.models import VideoUploadJob
from ai_processing.tasks import process_video_split

User = get_user_model()


class Command(BaseCommand):
    help = "Ingest a video (path or URL) and auto-split it into reel lessons."

    def add_arguments(self, parser):
        parser.add_argument("source", help="Local file path or http(s) URL")
        parser.add_argument("--course", required=True, help="Course title (get_or_create)")
        parser.add_argument("--instructor", default=None, help="Instructor email")
        parser.add_argument("--category", default="")
        parser.add_argument("--module", default="Lessons", help="Module title")
        parser.add_argument("--duration", type=float, default=None,
                            help="Source duration in seconds (required for URL / non-Cloudinary)")
        parser.add_argument("--clip-seconds", type=int, default=120)
        parser.add_argument("--strategy", default="time-based")
        parser.add_argument("--featured", action="store_true")
        parser.add_argument("--featured-rank", type=int, default=0)
        parser.add_argument("--draft", action="store_true",
                            help="Leave the course unpublished")
        parser.add_argument("--reset", action="store_true",
                            help="Delete existing auto-generated lessons in the module first")

    def handle(self, *args, **opts):
        instructor = self._resolve_instructor(opts["instructor"])

        course, created = Course.objects.get_or_create(
            title=opts["course"],
            defaults={
                "instructor": instructor,
                "category": opts["category"],
                "is_published": not opts["draft"],
            },
        )
        # Apply featured / publish state even on an existing course.
        dirty = []
        if opts["featured"] and (not course.is_featured or course.featured_rank != opts["featured_rank"]):
            course.is_featured = True
            course.featured_rank = opts["featured_rank"]
            dirty += ["is_featured", "featured_rank"]
        if not opts["draft"] and not course.is_published:
            course.is_published = True
            dirty.append("is_published")
        if dirty:
            course.save(update_fields=dirty)
        self.stdout.write(f"Course: {course.title} ({'created' if created else 'existing'}) "
                          f"featured={course.is_featured} rank={course.featured_rank}")

        next_order = (
            Module.objects.filter(course=course).count()
            if not Module.objects.filter(course=course, title=opts["module"]).exists()
            else Module.objects.get(course=course, title=opts["module"]).order
        )
        module, _ = Module.objects.get_or_create(
            course=course, title=opts["module"],
            defaults={"order": next_order},
        )

        if opts["reset"]:
            deleted, _ = Lesson.objects.filter(module=module, auto_generated=True).delete()
            self.stdout.write(f"Reset: removed {deleted} auto-generated lesson(s).")

        video_url, duration = self._resolve_source(opts["source"], opts["duration"])
        if not duration:
            raise CommandError("Could not determine duration — pass --duration <seconds>.")

        job = VideoUploadJob.objects.create(
            instructor=instructor,
            course=course,
            module=module,
            original_video_url=video_url,
            original_video_duration=duration,
            split_strategy=opts["strategy"],
            target_clip_duration=opts["clip_seconds"],
            status="pending",
        )

        # Run synchronously (.apply supplies the bound `self`; never call the bare fn).
        result = process_video_split.apply(args=[str(job.id)]).get()
        if result.get("status") != "done":
            raise CommandError(f"Split failed: {result.get('error')}")

        lessons = Lesson.objects.filter(module=module).order_by("order_index")
        self.stdout.write(self.style.SUCCESS(
            f"Split into {result['total_clips']} reel(s) in '{module.title}':"
        ))
        for lesson in lessons.filter(auto_generated=True):
            self.stdout.write(
                f"  • {lesson.title}  [{lesson.start_offset:.0f}s–{lesson.end_offset:.0f}s]"
            )
        self.stdout.write(self.style.SUCCESS(
            f"Done. course_id={course.id}  job_id={job.id}"
        ))

    def _resolve_instructor(self, email):
        if email:
            user, created = User.objects.get_or_create(
                email=email,
                defaults={"username": email.split("@")[0], "is_instructor": True},
            )
            if not user.is_instructor:
                user.is_instructor = True
                user.save(update_fields=["is_instructor"])
            return user
        user = User.objects.filter(is_instructor=True).first()
        if not user:
            raise CommandError("No instructor found — pass --instructor <email>.")
        return user

    def _resolve_source(self, source, duration):
        """Return (video_url, duration). Uploads local files to Cloudinary if possible."""
        if source.startswith(("http://", "https://")):
            return source, duration

        if not os.path.exists(source):
            raise CommandError(f"Local file not found: {source}")

        if settings.CLOUDINARY_CLOUD_NAME and settings.CLOUDINARY_API_KEY:
            try:
                import cloudinary
                import cloudinary.uploader
                cloudinary.config(
                    cloud_name=settings.CLOUDINARY_CLOUD_NAME,
                    api_key=settings.CLOUDINARY_API_KEY,
                    api_secret=settings.CLOUDINARY_API_SECRET,
                )
                self.stdout.write("Uploading to Cloudinary (this can take a while)…")
                res = cloudinary.uploader.upload_large(source, resource_type="video")
                return res["secure_url"], duration or res.get("duration")
            except Exception as e:
                self.stderr.write(self.style.WARNING(f"Cloudinary upload failed: {e}"))

        # Fallback: register a file:// URL so the data shape is testable, but warn.
        self.stderr.write(self.style.WARNING(
            "No Cloudinary upload performed. The media proxy only allows "
            "res.cloudinary.com, so on-device playback will NOT work for this URL. "
            "Provide a Cloudinary URL for real playback."
        ))
        return f"file://{os.path.abspath(source)}", duration
