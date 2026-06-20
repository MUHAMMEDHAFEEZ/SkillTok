from django.db.models import F
from django.shortcuts import get_object_or_404
from rest_framework import permissions, views
from rest_framework.response import Response

from courses.models import Lesson
from courses.serializers import LessonReelSerializer
from courses.reel_utils import build_reel_context
from .models import LessonLike, LessonBookmark


class LikeToggleView(views.APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, lesson_id):
        lesson = get_object_or_404(Lesson, id=lesson_id, is_published=True)
        LessonLike.objects.get_or_create(user=request.user, lesson=lesson)
        return Response({"liked": True, "like_count": lesson.likes.count()})

    def delete(self, request, lesson_id):
        lesson = get_object_or_404(Lesson, id=lesson_id, is_published=True)
        LessonLike.objects.filter(user=request.user, lesson=lesson).delete()
        return Response({"liked": False, "like_count": lesson.likes.count()})


class BookmarkToggleView(views.APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, lesson_id):
        lesson = get_object_or_404(Lesson, id=lesson_id, is_published=True)
        LessonBookmark.objects.get_or_create(user=request.user, lesson=lesson)
        return Response({"bookmarked": True})

    def delete(self, request, lesson_id):
        lesson = get_object_or_404(Lesson, id=lesson_id, is_published=True)
        LessonBookmark.objects.filter(user=request.user, lesson=lesson).delete()
        return Response({"bookmarked": False})


class ShareView(views.APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, lesson_id):
        get_object_or_404(Lesson, id=lesson_id, is_published=True)
        Lesson.objects.filter(id=lesson_id).update(share_count=F("share_count") + 1)
        share_count = Lesson.objects.values_list("share_count", flat=True).get(id=lesson_id)
        return Response({"share_count": share_count})


class LikeListView(views.APIView):
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        likes = (
            LessonLike.objects.filter(user=request.user, lesson__is_published=True)
            .select_related(
                "lesson__module__course", "lesson__module__course__instructor"
            )
            .order_by("-created_at")
        )
        lessons = [lk.lesson for lk in likes]
        ctx = build_reel_context(request, lessons)
        return Response(LessonReelSerializer(lessons, many=True, context=ctx).data)


class BookmarkListView(views.APIView):
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        bookmarks = (
            LessonBookmark.objects.filter(user=request.user, lesson__is_published=True)
            .select_related(
                "lesson__module__course", "lesson__module__course__instructor"
            )
            .order_by("-created_at")
        )
        lessons = [bm.lesson for bm in bookmarks]
        ctx = build_reel_context(request, lessons)
        return Response(LessonReelSerializer(lessons, many=True, context=ctx).data)
