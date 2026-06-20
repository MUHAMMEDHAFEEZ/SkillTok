from rest_framework import generics, permissions
from .models import Lesson
from .serializers import LessonSerializer


class LessonDetailView(generics.RetrieveAPIView):
    queryset = Lesson.objects.filter(is_published=True)
    serializer_class = LessonSerializer

    def get_object(self):
        obj = super().get_object()
        Lesson.objects.filter(id=obj.id).update(view_count=models.F("view_count") + 1)
        obj.refresh_from_db()
        return obj


from django.db import models
