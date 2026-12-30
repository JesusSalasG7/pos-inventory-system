"""Rutas raíz: health check, admin, API v1 y documentación OpenAPI."""

from django.contrib import admin
from django.http import HttpRequest, JsonResponse
from django.urls import include, path
from drf_spectacular.views import SpectacularAPIView, SpectacularSwaggerView


def health_check(_request: HttpRequest) -> JsonResponse:
    """Comprobación ligera de vida para el servidor (sin autenticación)."""
    return JsonResponse({"status": "ok"})


api_v1_patterns = [
    path("", include("apps.auth.api.urls")),
    path("", include("apps.branches.api.urls")),
    path("", include("apps.inventory.api.urls")),
    path("", include("apps.exchange_rate.api.urls")),
    path("", include("apps.cash_sessions.api.urls")),
    path("", include("apps.sales.api.urls")),
    path("", include("apps.credits.api.urls")),
    path("", include("apps.statistics.api.urls")),
]

urlpatterns = [
    path("health/", health_check, name="health"),
    path("admin/", admin.site.urls),
    path("api/v1/", include(api_v1_patterns)),
    path("api/schema/", SpectacularAPIView.as_view(), name="schema"),
    path("api/docs/", SpectacularSwaggerView.as_view(url_name="schema"), name="docs"),
]
