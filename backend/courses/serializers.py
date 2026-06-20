from urllib.parse import quote

from django.conf import settings
from rest_framework import serializers
from .models import Course, Module, Lesson


def proxy_cloudinary_url(serializer, raw):
    """Rewrite a Cloudinary URL (video or image) to the local Django media proxy.

    The test device can only reach Django over localhost (USB), so media must be
    streamed through `/api/media-proxy/`. Only rewrites in DEBUG and only for
    Cloudinary URLs; otherwise returns the original URL unchanged.
    See courses/media_proxy.py for the why.
    """
    if not settings.DEBUG or not raw or "res.cloudinary.com" not in raw:
        return raw
    request = serializer.context.get("request")
    path = f"/api/media-proxy/?url={quote(raw, safe='')}"
    return request.build_absolute_uri(path) if request else path


class _VideoUrlMixin(serializers.Serializer):
    video_url = serializers.SerializerMethodField()

    def get_video_url(self, obj):
        return proxy_cloudinary_url(self, obj.video_url)


class LessonSerializer(_VideoUrlMixin, serializers.ModelSerializer):
    class Meta:
        model = Lesson
        fields = [
            "id", "module", "title", "description", "video_url",
            "thumbnail_url", "duration", "order_index", "auto_generated",
            "start_offset", "end_offset",
            "transcript", "ai_tags", "is_published", "view_count",
            "created_at", "updated_at",
        ]
        read_only_fields = ["id", "view_count", "created_at", "updated_at"]


class LessonBriefSerializer(_VideoUrlMixin, serializers.ModelSerializer):
    class Meta:
        model = Lesson
        fields = [
            "id", "title", "video_url", "thumbnail_url",
            "duration", "order_index", "auto_generated", "view_count",
            "start_offset", "end_offset",
        ]


class LessonReelSerializer(_VideoUrlMixin, serializers.ModelSerializer):
    """Flat reel shape: a lesson + its course/instructor context + per-user flags.

    `liked`/`saved`/`like_count` are read from context sets that the view computes
    once per page (avoids an N+1). Keeps `_VideoUrlMixin` so video_url stays proxied
    in DEBUG.
    """
    course_id = serializers.UUIDField(source="module.course.id", read_only=True)
    course_title = serializers.CharField(source="module.course.title", read_only=True)
    course_is_featured = serializers.BooleanField(
        source="module.course.is_featured", read_only=True
    )
    instructor_id = serializers.UUIDField(
        source="module.course.instructor_id", read_only=True
    )
    instructor_name = serializers.CharField(
        source="module.course.instructor.username", read_only=True
    )
    instructor_avatar = serializers.CharField(
        source="module.course.instructor.avatar", read_only=True, allow_null=True
    )
    liked = serializers.SerializerMethodField()
    saved = serializers.SerializerMethodField()
    like_count = serializers.SerializerMethodField()
    thumbnail_url = serializers.SerializerMethodField()

    class Meta:
        model = Lesson
        fields = [
            "id", "title", "description", "video_url", "thumbnail_url",
            "duration", "order_index", "auto_generated", "view_count",
            "share_count", "start_offset", "end_offset",
            "course_id", "course_title", "course_is_featured",
            "instructor_id", "instructor_name", "instructor_avatar",
            "liked", "saved", "like_count",
        ]

    def get_thumbnail_url(self, obj):
        return proxy_cloudinary_url(self, obj.thumbnail_url)

    def get_liked(self, obj):
        return obj.id in self.context.get("liked_ids", set())

    def get_saved(self, obj):
        return obj.id in self.context.get("saved_ids", set())

    def get_like_count(self, obj):
        return self.context.get("like_counts", {}).get(obj.id, 0)


class ModuleSerializer(serializers.ModelSerializer):
    lessons = LessonBriefSerializer(many=True, read_only=True)

    class Meta:
        model = Module
        fields = ["id", "course", "title", "description", "order", "lessons"]


class ModuleWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = Module
        fields = ["id", "course", "title", "description", "order"]


class CourseListSerializer(serializers.ModelSerializer):
    instructor_name = serializers.CharField(source="instructor.username", read_only=True)
    lesson_count = serializers.IntegerField(read_only=True)

    class Meta:
        model = Course
        fields = [
            "id", "title", "description", "thumbnail", "category",
            "instructor", "instructor_name", "is_published", "is_featured",
            "lesson_count", "created_at",
        ]


class CourseDetailSerializer(serializers.ModelSerializer):
    instructor_name = serializers.CharField(source="instructor.username", read_only=True)
    modules = ModuleSerializer(many=True, read_only=True)

    class Meta:
        model = Course
        fields = [
            "id", "title", "description", "thumbnail", "category",
            "instructor", "instructor_name", "is_published",
            "modules", "created_at", "updated_at",
        ]
