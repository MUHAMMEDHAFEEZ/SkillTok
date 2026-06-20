from rest_framework import serializers
from .models import WatchEvent, UserLessonAnalytics


class WatchEventSerializer(serializers.ModelSerializer):
    class Meta:
        model = WatchEvent
        fields = ["id", "user", "lesson", "action", "position", "timestamp"]
        read_only_fields = ["id", "user", "timestamp"]

    def create(self, validated_data):
        validated_data["user"] = self.context["request"].user
        event = super().create(validated_data)

        analytics, _ = UserLessonAnalytics.objects.get_or_create(
            user=validated_data["user"],
            lesson=validated_data["lesson"],
        )

        action = validated_data["action"]
        position = validated_data.get("position", 0)

        if action == "play":
            pass
        elif action == "pause":
            analytics.pause_count += 1
            analytics.watch_time_seconds += position
        elif action == "skip":
            analytics.skip_count += 1
        elif action == "complete":
            analytics.is_completed = True
            analytics.completion_rate = 1.0
        elif action == "rewatch":
            analytics.rewatch_count += 1

        analytics.last_position = position
        if not analytics.is_completed and event.lesson.duration > 0:
            analytics.completion_rate = min(
                position / event.lesson.duration, 0.99
            )

        analytics.save()

        user = validated_data["user"]
        user.total_watch_time = UserLessonAnalytics.objects.filter(
            user=user
        ).aggregate(total=models.Sum("watch_time_seconds"))["total"] or 0
        user.save(update_fields=["total_watch_time"])

        return event


from django.db import models
