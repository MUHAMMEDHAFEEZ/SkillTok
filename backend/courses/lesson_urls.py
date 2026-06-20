from django.urls import path
from . import lesson_views

urlpatterns = [
    path("<uuid:pk>/", lesson_views.LessonDetailView.as_view(), name="lesson-detail"),
]
