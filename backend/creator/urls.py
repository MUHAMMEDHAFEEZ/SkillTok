from django.urls import path
from . import views

urlpatterns = [
    path("upload/", views.UploadVideoView.as_view(), name="creator-upload"),
    path("dashboard/", views.CreatorDashboardView.as_view(), name="creator-dashboard"),
    path("videos/", views.CreatorVideoListView.as_view(), name="creator-videos"),
    path("analytics/", views.CreatorAnalyticsView.as_view(), name="creator-analytics"),
    path("upload/<uuid:pk>/", views.UploadJobStatusView.as_view(), name="creator-upload-status"),
]
