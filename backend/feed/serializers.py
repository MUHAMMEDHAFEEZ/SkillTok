from rest_framework import serializers
from courses.serializers import LessonBriefSerializer, CourseListSerializer


class FeedItemSerializer(serializers.Serializer):
    lesson = LessonBriefSerializer(read_only=True)
    recommendation_score = serializers.FloatField()
    reason = serializers.CharField()


class CourseFeedItemSerializer(serializers.Serializer):
    course = CourseListSerializer(read_only=True)
    lessons = LessonBriefSerializer(many=True, read_only=True)
    recommendation_score = serializers.FloatField()
    reason = serializers.CharField()
