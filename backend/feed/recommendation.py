from django.db.models import Q, F, Count, Sum, Case, When, FloatField, Value, Avg
from django.db.models.functions import Coalesce
from analytics.models import UserLessonAnalytics
from courses.models import Lesson, Course
from datetime import timedelta
from django.utils import timezone


def get_feed_for_user(user, limit=20):
    watched_lesson_ids = UserLessonAnalytics.objects.filter(
        user=user
    ).values_list("lesson_id", flat=True)

    watched_analytics = UserLessonAnalytics.objects.filter(user=user).select_related(
        "lesson__module__course"
    )
    watched_lessons = [a.lesson for a in watched_analytics]

    preferred_categories = set()
    preferred_instructors = set()
    watched_course_ids = set()
    for lesson in watched_lessons:
        course = lesson.module.course
        if course.category:
            preferred_categories.add(course.category)
        preferred_instructors.add(course.instructor_id)
        watched_course_ids.add(course.id)

    user_engagement_scores = {
        a.lesson_id: a.interaction_score for a in watched_analytics
    }

    base_qs = Lesson.objects.filter(
        is_published=True, module__course__is_published=True
    )

    category_q = Q(module__course__category__in=preferred_categories) if preferred_categories else Q()
    instructor_q = Q(module__course__instructor__in=preferred_instructors) if preferred_instructors else Q()
    same_course_q = Q(module__course__in=watched_course_ids) if watched_course_ids else Q()

    candidate_lessons = base_qs.filter(
        category_q | instructor_q | same_course_q
    ).exclude(
        id__in=watched_lesson_ids
    ).distinct()

    trending_window = timezone.now() - timedelta(days=7)
    trending_lessons = base_qs.filter(
        view_count__gte=10,
        created_at__gte=trending_window,
    ).exclude(
        id__in=watched_lesson_ids
    ).annotate(
        trending_score=Coalesce("view_count", 0)
    ).order_by("-trending_score")[:10]

    trending_ids = set(trending_lessons.values_list("id", flat=True))

    from analytics.models import UserLessonAnalytics as ULA
    global_stats = ULA.objects.values("lesson").annotate(
        total_watch=Sum("watch_time_seconds"),
        avg_completion=Coalesce(F("completion_rate"), 0.0),
        rewatches=Sum("rewatch_count"),
    )

    global_scores = {}
    for stat in global_stats:
        lid = stat["lesson"]
        global_scores[lid] = (
            (stat["total_watch"] or 0) * 0.4
            + (stat["avg_completion"] or 0) * 0.3
            + (stat["rewatches"] or 0) * 0.2
        )

    scored_lessons = []
    for lesson in candidate_lessons:
        behavior_score = user_engagement_scores.get(
            next(
                (lid for lid in user_engagement_scores
                 if lid == lesson.id),
                None,
            ), 0
        )

        content_score = 0
        course = lesson.module.course
        if course.category in preferred_categories:
            content_score += 0.5
        if course.instructor_id in preferred_instructors:
            content_score += 0.3
        if course.id in watched_course_ids:
            content_score += 0.2

        global_score = global_scores.get(lesson.id, 0)
        trending_score = 50.0 if lesson.id in trending_ids else 0

        final_score = (
            behavior_score * 0.5
            + content_score * 30.0
            + global_score * 0.15
            + trending_score * 0.05
        )

        scored_lessons.append((final_score, lesson))

    scored_lessons.sort(key=lambda x: -x[0])

    reasons = []
    for score, lesson in scored_lessons[:5]:
        course = lesson.module.course
        if course.id in watched_course_ids:
            reasons.append(f"because you're learning {course.title}")
        elif course.category in preferred_categories:
            reasons.append(f"because you like {course.category}")
        elif course.instructor_id in preferred_instructors:
            reasons.append(f"by {course.instructor.username}")
        else:
            reasons.append("trending now")

    results = []
    for i, (score, lesson) in enumerate(scored_lessons[:limit]):
        reason = reasons[i] if i < len(reasons) else ""
        results.append({
            "lesson": lesson,
            "recommendation_score": round(score, 2),
            "reason": reason,
        })

    return results


def get_course_feed_for_user(user, limit=10):
    watched_analytics = UserLessonAnalytics.objects.filter(
        user=user
    ).select_related("lesson__module__course")

    watched_course_ids = set()
    preferred_categories = set()
    preferred_instructors = set()
    for a in watched_analytics:
        c = a.lesson.module.course
        watched_course_ids.add(c.id)
        if c.category:
            preferred_categories.add(c.category)
        preferred_instructors.add(c.instructor_id)

    courses = Course.objects.filter(is_published=True).annotate(
        lesson_count=Count("modules__lessons"),
        total_views=Coalesce(Sum("modules__lessons__view_count"), 0, output_field=FloatField()),
    )

    course_ids = [c.id for c in courses]
    all_lessons = Lesson.objects.filter(
        module__course_id__in=course_ids, is_published=True
    ).order_by("module__order", "order_index").select_related("module")

    lessons_by_course: dict[str, list[Lesson]] = {}
    for lesson in all_lessons:
        cid = lesson.module.course_id
        lessons_by_course.setdefault(cid, []).append(lesson)

    scored_courses = []
    for course in courses:
        score = 0
        if course.id in watched_course_ids:
            score += 30
        if course.category in preferred_categories:
            score += 20
        if course.instructor_id in preferred_instructors:
            score += 15
        score += min(course.total_views * 0.5, 20)
        score += min(course.lesson_count * 2, 15)

        reason = ""
        if course.id in watched_course_ids:
            reason = f"continue learning {course.title}"
        elif course.category in preferred_categories:
            reason = f"because you like {course.category}"
        elif course.instructor_id in preferred_instructors:
            reason = f"by {course.instructor.username}"
        else:
            reason = "popular now"

        lessons = lessons_by_course.get(course.id, [])
        scored_courses.append({
            "course": course,
            "lessons": lessons,
            "recommendation_score": round(score, 2),
            "reason": reason,
        })

    scored_courses.sort(key=lambda x: -x["recommendation_score"])
    return scored_courses[:limit]


def get_reel_feed_for_user(user, limit=20):
    """Flat list of lesson reels: featured course(s) first, then recommendations.

    Featured reels are fetched independently of the scorer so they always appear
    first even for a returning user who already watched them (the scorer excludes
    watched lessons). Returns Lesson instances with course/instructor preloaded.
    """
    featured_lessons = list(
        Lesson.objects.filter(
            is_published=True,
            module__course__is_published=True,
            module__course__is_featured=True,
        )
        .select_related("module__course", "module__course__instructor")
        .order_by("module__course__featured_rank", "module__order", "order_index")
    )
    featured_ids = {lesson.id for lesson in featured_lessons}

    # Recommended lessons (scored), minus anything already in the featured block.
    recommended_ids = [
        item["lesson"].id
        for item in get_feed_for_user(user, limit=limit)
        if item["lesson"].id not in featured_ids
    ]
    # Re-fetch with select_related, preserving the scored order (fixes an N+1).
    rec_map = Lesson.objects.filter(id__in=recommended_ids).select_related(
        "module__course", "module__course__instructor"
    ).in_bulk()
    recommended = [rec_map[i] for i in recommended_ids if i in rec_map]

    result = featured_lessons + recommended
    # Never truncate the featured block.
    return result[: max(limit, len(featured_lessons))]
