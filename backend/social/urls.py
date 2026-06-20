from django.urls import path
from . import views

urlpatterns = [
    path("likes/", views.LikeListView.as_view(), name="like-list"),
    path("likes/<uuid:lesson_id>/", views.LikeToggleView.as_view(), name="like-toggle"),
    path("bookmarks/", views.BookmarkListView.as_view(), name="bookmark-list"),
    path("bookmarks/<uuid:lesson_id>/", views.BookmarkToggleView.as_view(), name="bookmark-toggle"),
    path("share/<uuid:lesson_id>/", views.ShareView.as_view(), name="share"),
]
