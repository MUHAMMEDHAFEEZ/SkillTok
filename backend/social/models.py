import uuid
from django.db import models
from django.conf import settings


class LessonLike(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE,
        related_name="lesson_likes",
    )
    lesson = models.ForeignKey(
        "courses.Lesson", on_delete=models.CASCADE, related_name="likes",
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ["user", "lesson"]
        indexes = [
            models.Index(fields=["user", "-created_at"]),
            models.Index(fields=["lesson"]),
        ]

    def __str__(self):
        return f"{self.user_id} ♥ {self.lesson_id}"


class LessonBookmark(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE,
        related_name="lesson_bookmarks",
    )
    lesson = models.ForeignKey(
        "courses.Lesson", on_delete=models.CASCADE, related_name="bookmarks",
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ["user", "lesson"]
        indexes = [
            models.Index(fields=["user", "-created_at"]),
            models.Index(fields=["lesson"]),
        ]

    def __str__(self):
        return f"{self.user_id} ⭑ {self.lesson_id}"
