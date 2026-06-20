from django.contrib import admin
from .models import LessonLike, LessonBookmark


@admin.register(LessonLike)
class LessonLikeAdmin(admin.ModelAdmin):
    list_display = ("user", "lesson", "created_at")
    raw_id_fields = ("user", "lesson")
    search_fields = ("user__email", "lesson__title")


@admin.register(LessonBookmark)
class LessonBookmarkAdmin(admin.ModelAdmin):
    list_display = ("user", "lesson", "created_at")
    raw_id_fields = ("user", "lesson")
    search_fields = ("user__email", "lesson__title")
