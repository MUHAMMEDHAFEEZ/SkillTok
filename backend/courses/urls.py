from django.urls import path, include
from rest_framework.routers import DefaultRouter
from . import views

router = DefaultRouter()
router.register(r"", views.CourseViewSet, basename="course")

urlpatterns = [
    path("modules/", include([
        path("", views.ModuleViewSet.as_view({"get": "list", "post": "create"}), name="module-list"),
        path("<uuid:pk>/", views.ModuleViewSet.as_view(
            {"get": "retrieve", "put": "update", "patch": "partial_update", "delete": "destroy"}
        ), name="module-detail"),
    ])),
    path("", include(router.urls)),
]
