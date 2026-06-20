"""Shared helper to build the per-page context for LessonReelSerializer.

Computes liked_ids / saved_ids / like_counts in 3 bounded queries for a list of
lessons, so the serializer's liked/saved/like_count fields don't trigger an N+1.
Used by the reel feed, the per-course reels action, and the social list views.
"""
from django.db.models import Count


def build_reel_context(request, lessons):
    from social.models import LessonLike, LessonBookmark  # lazy: avoid import cycles

    ids = [lesson.id for lesson in lessons]
    liked_ids = set(
        LessonLike.objects.filter(user=request.user, lesson_id__in=ids)
        .values_list("lesson_id", flat=True)
    )
    saved_ids = set(
        LessonBookmark.objects.filter(user=request.user, lesson_id__in=ids)
        .values_list("lesson_id", flat=True)
    )
    like_counts = dict(
        LessonLike.objects.filter(lesson_id__in=ids)
        .values("lesson_id")
        .annotate(c=Count("id"))
        .values_list("lesson_id", "c")
    )
    return {
        "request": request,
        "liked_ids": liked_ids,
        "saved_ids": saved_ids,
        "like_counts": like_counts,
    }
