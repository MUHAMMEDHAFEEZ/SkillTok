from django.contrib import admin
from django.urls import path, include
from django.conf import settings
from django.conf.urls.static import static
from drf_spectacular.views import SpectacularAPIView, SpectacularSwaggerView
from courses.media_proxy import media_proxy

urlpatterns = [
    path("admin/", admin.site.urls),
    path("api/media-proxy/", media_proxy, name="media-proxy"),
    path("api/auth/", include("accounts.urls")),
    path("api/courses/", include("courses.urls")),
    path("api/lessons/", include("courses.lesson_urls")),
    path("api/feed/", include("feed.urls")),
    path("api/track/", include("analytics.urls")),
    path("api/creator/", include("creator.urls")),
    path("api/social/", include("social.urls")),
    path("api/schema/", SpectacularAPIView.as_view(), name="schema"),
    path("api/docs/", SpectacularSwaggerView.as_view(url_name="schema"), name="docs"),
]

if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
