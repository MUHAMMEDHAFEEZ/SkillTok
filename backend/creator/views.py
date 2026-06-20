from rest_framework import generics, permissions, status, views
from rest_framework.response import Response
from courses.models import Course, Lesson
from .models import VideoUploadJob
from .serializers import (
    VideoUploadSerializer, DashboardCourseSerializer,
    CreatorLessonSerializer, UploadJobStatusSerializer,
)
from analytics.models import UserLessonAnalytics
from django.db.models import Sum, Avg, Count


class UploadVideoView(generics.CreateAPIView):
    queryset = VideoUploadJob.objects.all()
    serializer_class = VideoUploadSerializer
    permission_classes = [permissions.IsAuthenticated]

    def perform_create(self, serializer):
        job = serializer.save(instructor=self.request.user)
        from ai_processing.tasks import process_video_split
        try:
            process_video_split.delay(str(job.id))
        except Exception:
            # Broker (Redis) unavailable — run the split synchronously in-process.
            process_video_split.apply(args=[str(job.id)])


class CreatorDashboardView(views.APIView):
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        courses = Course.objects.filter(instructor=request.user)
        courses_data = DashboardCourseSerializer(courses, many=True).data

        total_views = sum(c["total_views"] for c in courses_data)
        total_students = UserLessonAnalytics.objects.filter(
            lesson__module__course__instructor=request.user
        ).values("user").distinct().count()

        recent_uploads = VideoUploadJob.objects.filter(
            instructor=request.user
        )[:5]
        uploads_data = UploadJobStatusSerializer(recent_uploads, many=True).data

        return Response({
            "courses": courses_data,
            "total_views": total_views,
            "total_students": total_students,
            "total_courses": courses.count(),
            "recent_uploads": uploads_data,
        })


class CreatorVideoListView(generics.ListAPIView):
    serializer_class = CreatorLessonSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Lesson.objects.filter(
            module__course__instructor=self.request.user
        ).select_related("module__course")


class CreatorAnalyticsView(views.APIView):
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        courses = Course.objects.filter(instructor=request.user)
        course_ids = courses.values_list("id", flat=True)

        lesson_analytics = UserLessonAnalytics.objects.filter(
            lesson__module__course__in=course_ids
        )

        total_views = lesson_analytics.count()
        total_watch_time = lesson_analytics.aggregate(
            total=Sum("watch_time_seconds")
        )["total"] or 0
        avg_completion = lesson_analytics.aggregate(
            avg=Avg("completion_rate")
        )["avg"] or 0

        performance_by_course = []
        for course in courses:
            ca = UserLessonAnalytics.objects.filter(
                lesson__module__course=course
            )
            performance_by_course.append({
                "course_id": str(course.id),
                "course_title": course.title,
                "views": ca.count(),
                "avg_completion": round(
                    ca.aggregate(avg=Avg("completion_rate"))["avg"] or 0, 2
                ),
                "avg_watch_time": round(
                    ca.aggregate(avg=Avg("watch_time_seconds"))["avg"] or 0, 2
                ),
            })

        return Response({
            "total_views": total_views,
            "total_watch_time_hours": round(total_watch_time / 3600, 2),
            "avg_completion_rate": round(avg_completion, 2),
            "performance_by_course": performance_by_course,
        })


class UploadJobStatusView(generics.RetrieveAPIView):
    queryset = VideoUploadJob.objects.all()
    serializer_class = UploadJobStatusSerializer
    permission_classes = [permissions.IsAuthenticated]
