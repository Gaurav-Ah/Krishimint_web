"""
URL configuration for config project.

The `urlpatterns` list routes URLs to views. For more information please see:
    https://docs.djangoproject.com/en/6.0/topics/http/urls/
Examples:
Function views
    1. Add an import:  from my_app import views
    2. Add a URL to urlpatterns:  path('', views.home, name='home')
Class-based views
    1. Add an import:  from other_app.views import Home
    2. Add a URL to urlpatterns:  path('', Home.as_view(), name='home')
Including another URLconf
    1. Import the include() function: from django.urls import include, path
    2. Add a URL to urlpatterns:  path('blog/', include('blog.urls'))
"""
from django.contrib import admin
from django.http import HttpResponse, JsonResponse
from django.urls import path, include, re_path
from django.conf import settings
from django.conf.urls.static import static
from rest_framework import permissions

from drf_yasg.views import get_schema_view
from drf_yasg import openapi


def health_check(_request):
    return JsonResponse({"status": "ok", "service": "krishimint-api"})


def spa_index(_request):
    index_path = getattr(settings, "FRONTEND_DIST_DIR", None)
    if index_path:
        index_file = index_path / "index.html"
        if index_file.exists():
            return HttpResponse(index_file.read_text(encoding="utf-8"), content_type="text/html")
    return JsonResponse({"status": "ok", "message": "KrishiMint API running. Build frontend/ to serve UI."})

schema_view = get_schema_view(
    openapi.Info(
        title="KRISHIMENT API",
        default_version="v1",
        description="Farmer-Labour Hiring Platform API",
        contact=openapi.Contact(email="support@krishiment.com"),
    ),
    public=True,
    permission_classes=[permissions.AllowAny],
)
urlpatterns = [
    path('health/', health_check, name='health-check'),
    path('admin/', admin.site.urls),
    path("api/v1/", include("api.v1.urls")),
    path(
        "swagger/",
        schema_view.with_ui("swagger", cache_timeout=0),
        name="schema-swagger-ui",
    ),
    path(
        "redoc/",
        schema_view.with_ui("redoc", cache_timeout=0),
        name="schema-redoc",
    ),
]

urlpatterns += static(
    settings.MEDIA_URL,
    document_root=settings.MEDIA_ROOT,
)

urlpatterns += [
    re_path(r"^(?!api/|admin/|swagger/|redoc/|static/|media/|health/).*$", spa_index, name="spa-index"),
]

