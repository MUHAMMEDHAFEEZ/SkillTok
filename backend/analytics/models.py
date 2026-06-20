import uuid
from django.db import models
from django.conf import settings
from django.db.models import F


class UserLessonAnalytics(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="lesson_analytics",
    )
    lesson = models.ForeignKey(
        "courses.Lesson", on_delete=models.CASCADE, related_name="analytics"
    )
    watch_time_seconds = models.FloatField(default=0.0)
    completion_rate = models.FloatField(default=0.0)
    last_position = models.FloatField(default=0.0)
    rewatch_count = models.IntegerField(default=0)
    skip_count = models.IntegerField(default=0)
    pause_count = models.IntegerField(default=0)
    is_completed = models.BooleanField(default=False)
    first_watched_at = models.DateTimeField(auto_now_add=True)
    last_watched_at = models.DateTimeField(auto_now=True)

    class Meta:
        unique_together = ["user", "lesson"]
        indexes = [
            models.Index(fields=["user", "-last_watched_at"]),
            models.Index(fields=["completion_rate"]),
        ]

    @property
    def interaction_score(self):
        return (
            self.watch_time_seconds * 0.4
            + self.completion_rate * 0.3
            + self.rewatch_count * 0.2
            - self.skip_count * 0.1
        )

    def __str__(self):
        return f"{self.user.email} - {self.lesson.title}"


class WatchEvent(models.Model):
    ACTION_CHOICES = [
        ("play", "Play"),
        ("pause", "Pause"),
        ("skip", "Skip"),
        ("complete", "Complete"),
        ("rewatch", "Rewatch"),
    ]
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="watch_events"
    )
    lesson = models.ForeignKey(
        "courses.Lesson", on_delete=models.CASCADE, related_name="watch_events"
    )
    action = models.CharField(max_length=20, choices=ACTION_CHOICES)
    timestamp = models.DateTimeField(auto_now_add=True)
    position = models.FloatField(default=0.0)

    class Meta:
        ordering = ["-timestamp"]
        indexes = [
            models.Index(fields=["user", "lesson", "action"]),
        ]
