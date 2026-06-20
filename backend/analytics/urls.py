from django.urls import path
from . import views

urlpatterns = [
    path("watch/", views.TrackWatchView.as_view(), name="track-watch"),
]
