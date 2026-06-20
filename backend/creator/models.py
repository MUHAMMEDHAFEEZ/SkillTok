import uuid
from django.db import models
from django.conf import settings


class VideoUploadJob(models.Model):
    STATUS_CHOICES = [
        ("pending", "Pending"),
        ("processing", "Processing"),
        ("done", "Done"),
        ("failed", "Failed"),
    ]
    SPLIT_STRATEGIES = [
        ("time-based", "Time Based"),
        ("scene-based", "Scene Based"),
        ("hybrid", "Hybrid"),
    ]
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    instructor = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="upload_jobs",
    )
    course = models.ForeignKey(
        "courses.Course", on_delete=models.CASCADE, related_name="upload_jobs"
    )
    module = models.ForeignKey(
        "courses.Module", on_delete=models.SET_NULL, null=True, blank=True,
        related_name="upload_jobs"
    )
    original_video_url = models.URLField()
    original_video_duration = models.FloatField(default=0.0)
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default="pending")
    split_strategy = models.CharField(
        max_length=20, choices=SPLIT_STRATEGIES, default="time-based"
    )
    target_clip_duration = models.IntegerField(
        default=120, help_text="Target clip duration in seconds"
    )
    error_message = models.TextField(blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["-created_at"]

    def __str__(self):
        return f"UploadJob {self.id} - {self.status}"
