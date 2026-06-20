import uuid
from django.db import models
from django.conf import settings


class Course(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    title = models.CharField(max_length=255)
    description = models.TextField(blank=True, default="")
    thumbnail = models.URLField(blank=True, null=True)
    category = models.CharField(max_length=100, blank=True, default="")
    instructor = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="courses",
    )
    is_published = models.BooleanField(default=False)
    is_featured = models.BooleanField(
        default=False, help_text="Pin this course to the top of the reel feed"
    )
    featured_rank = models.IntegerField(
        default=0, help_text="Lower = higher priority among featured courses"
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["-created_at"]
        indexes = [
            models.Index(fields=["category"]),
            models.Index(fields=["is_published"]),
            models.Index(fields=["is_featured", "featured_rank"]),
        ]

    def __str__(self):
        return self.title


class Module(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    course = models.ForeignKey(
        Course, on_delete=models.CASCADE, related_name="modules"
    )
    title = models.CharField(max_length=255)
    description = models.TextField(blank=True, default="")
    order = models.IntegerField(default=0)

    class Meta:
        ordering = ["order"]
        unique_together = ["course", "order"]

    def __str__(self):
        return f"{self.course.title} - {self.title}"


class Lesson(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    module = models.ForeignKey(
        Module, on_delete=models.CASCADE, related_name="lessons"
    )
    title = models.CharField(max_length=255)
    description = models.TextField(blank=True, default="")
    video_url = models.URLField()
    thumbnail_url = models.URLField(blank=True, null=True)
    duration = models.FloatField(default=0.0)
    order_index = models.IntegerField(default=0)
    auto_generated = models.BooleanField(default=False)
    start_offset = models.FloatField(default=0.0, help_text="Start time in seconds for this clip within the original video")
    end_offset = models.FloatField(default=0.0, help_text="End time in seconds for this clip within the original video")
    transcript = models.TextField(blank=True, null=True)
    ai_tags = models.JSONField(default=list, blank=True)
    is_published = models.BooleanField(default=True)
    view_count = models.BigIntegerField(default=0)
    share_count = models.BigIntegerField(default=0)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["order_index"]
        indexes = [
            models.Index(fields=["module", "order_index"]),
            models.Index(fields=["is_published"]),
        ]

    def __str__(self):
        return self.title
