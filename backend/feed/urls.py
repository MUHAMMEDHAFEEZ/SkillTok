from django.urls import path
from . import views

urlpatterns = [
    path("", views.FeedView.as_view(), name="feed"),
    path("courses/", views.CourseFeedView.as_view(), name="course-feed"),
    path("reels/", views.ReelFeedView.as_view(), name="reel-feed"),
]
