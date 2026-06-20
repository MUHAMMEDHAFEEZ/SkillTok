from rest_framework import serializers
from courses.serializers import CourseListSerializer, LessonSerializer
from courses.models import Course, Module, Lesson
from analytics.models import UserLessonAnalytics
from .models import VideoUploadJob
from django.db.models import Sum, Avg, Count


class VideoUploadSerializer(serializers.ModelSerializer):
    class Meta:
        model = VideoUploadJob
        fields = [
            "id", "course", "module", "original_video_url",
            "original_video_duration", "status", "split_strategy",
            "target_clip_duration", "created_at",
        ]
        read_only_fields = ["id", "status", "created_at"]


class DashboardCourseSerializer(serializers.ModelSerializer):
    total_views = serializers.SerializerMethodField()
    total_lessons = serializers.SerializerMethodField()
    avg_watch_time = serializers.SerializerMethodField()
    total_students = serializers.SerializerMethodField()

    class Meta:
        model = Course
        fields = [
            "id", "title", "thumbnail", "is_published",
            "total_views", "total_lessons", "avg_watch_time",
            "total_students", "created_at",
        ]

    def get_total_views(self, obj):
        return Lesson.objects.filter(module__course=obj).aggregate(
            total=Sum("view_count")
        )["total"] or 0

    def get_total_lessons(self, obj):
        return Lesson.objects.filter(module__course=obj).count()

    def get_avg_watch_time(self, obj):
        result = UserLessonAnalytics.objects.filter(
            lesson__module__course=obj
        ).aggregate(avg=Avg("watch_time_seconds"))
        return round(result["avg"] or 0, 2)

    def get_total_students(self, obj):
        return UserLessonAnalytics.objects.filter(
            lesson__module__course=obj
        ).values("user").distinct().count()


class CreatorLessonSerializer(LessonSerializer):
    analytics_summary = serializers.SerializerMethodField()

    class Meta(LessonSerializer.Meta):
        fields = LessonSerializer.Meta.fields + ["analytics_summary"]

    def get_analytics_summary(self, obj):
        analytics = UserLessonAnalytics.objects.filter(lesson=obj)
        return {
            "total_watches": analytics.count(),
            "avg_completion": round(
                analytics.aggregate(avg=Avg("completion_rate"))["avg"] or 0, 2
            ),
            "avg_watch_time": round(
                analytics.aggregate(avg=Avg("watch_time_seconds"))["avg"] or 0, 2
            ),
            "total_rewatches": analytics.aggregate(
                total=Sum("rewatch_count")
            )["total"] or 0,
        }


class UploadJobStatusSerializer(serializers.ModelSerializer):
    class Meta:
        model = VideoUploadJob
        fields = "__all__"
        read_only_fields = ["id", "created_at", "updated_at"]
