from rest_framework import generics, permissions
from rest_framework.response import Response
from .recommendation import (
    get_feed_for_user, get_course_feed_for_user, get_reel_feed_for_user,
)
from .serializers import FeedItemSerializer, CourseFeedItemSerializer
from courses.serializers import LessonReelSerializer
from courses.reel_utils import build_reel_context


class FeedView(generics.GenericAPIView):
    permission_classes = [permissions.IsAuthenticated]
    serializer_class = FeedItemSerializer

    def get(self, request):
        limit = int(request.query_params.get("limit", 20))
        feed = get_feed_for_user(request.user, limit=limit)
        data = [
            {
                "lesson": item["lesson"],
                "recommendation_score": item["recommendation_score"],
                "reason": item["reason"],
            }
            for item in feed
        ]
        serializer = self.get_serializer(data, many=True)
        return Response(serializer.data)


class CourseFeedView(generics.GenericAPIView):
    permission_classes = [permissions.IsAuthenticated]
    serializer_class = CourseFeedItemSerializer

    def get(self, request):
        limit = int(request.query_params.get("limit", 10))
        feed = get_course_feed_for_user(request.user, limit=limit)
        serializer = self.get_serializer(feed, many=True)
        return Response(serializer.data)


class ReelFeedView(generics.GenericAPIView):
    """Flat reel feed (featured course first) — one lesson per reel."""
    permission_classes = [permissions.IsAuthenticated]
    serializer_class = LessonReelSerializer

    def get(self, request):
        limit = int(request.query_params.get("limit", 20))
        lessons = get_reel_feed_for_user(request.user, limit=limit)
        context = build_reel_context(request, lessons)
        serializer = LessonReelSerializer(lessons, many=True, context=context)
        return Response(serializer.data)
