from django.contrib import admin
from .models import Course, Module, Lesson


@admin.register(Course)
class CourseAdmin(admin.ModelAdmin):
    list_display = (
        "title", "category", "instructor",
        "is_published", "is_featured", "featured_rank", "created_at",
    )
    list_editable = ("is_published", "is_featured", "featured_rank")
    list_filter = ("is_published", "is_featured", "category")
    search_fields = ("title", "description")
    raw_id_fields = ("instructor",)


@admin.register(Module)
class ModuleAdmin(admin.ModelAdmin):
    list_display = ("title", "course", "order")
    list_filter = ("course",)
    search_fields = ("title",)
    raw_id_fields = ("course",)


@admin.register(Lesson)
class LessonAdmin(admin.ModelAdmin):
    list_display = (
        "title", "module", "order_index",
        "start_offset", "end_offset", "duration",
        "auto_generated", "is_published", "view_count",
    )
    list_filter = ("auto_generated", "is_published")
    search_fields = ("title",)
    raw_id_fields = ("module",)
