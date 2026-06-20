from django.db.models import Count
from rest_framework import viewsets, permissions, filters
from rest_framework.decorators import action
from rest_framework.response import Response
from django_filters.rest_framework import DjangoFilterBackend
from .models import Course, Module, Lesson
from .serializers import (
    CourseListSerializer, CourseDetailSerializer,
    ModuleSerializer, ModuleWriteSerializer, LessonReelSerializer,
)
from .reel_utils import build_reel_context


class CourseViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Course.objects.filter(is_published=True).annotate(
        lesson_count=Count("modules__lessons"),
    )
    filter_backends = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_fields = ["category", "instructor"]
    search_fields = ["title", "description"]
    ordering_fields = ["created_at", "title"]

    def get_serializer_class(self):
        if self.action == "list":
            return CourseListSerializer
        return CourseDetailSerializer

    @action(detail=True, methods=["get"], url_path="lessons")
    def lessons(self, request, pk=None):
        """A course's published lessons in order, as reels (with per-user flags)."""
        course = self.get_object()
        lessons = list(
            Lesson.objects.filter(module__course=course, is_published=True)
            .select_related("module__course", "module__course__instructor")
            .order_by("module__order", "order_index")
        )
        context = build_reel_context(request, lessons)
        serializer = LessonReelSerializer(lessons, many=True, context=context)
        return Response(serializer.data)


class ModuleViewSet(viewsets.ModelViewSet):
    queryset = Module.objects.all()
    filter_backends = [DjangoFilterBackend]
    filterset_fields = ["course"]

    def get_serializer_class(self):
        if self.action in ("create", "update", "partial_update"):
            return ModuleWriteSerializer
        return ModuleSerializer
