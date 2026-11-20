from django.urls import path,include
from voice.views import VoiceFormView

urlpatterns = [
    path('voice-form/', VoiceFormView.as_view()),
    path("auth/", include("accounts.urls")),
    path("jobs/", include("jobs.urls")),
    path(
        "dashboard/",
        include("dashboard.urls"),
    ),
    path(
        "farmer/",
        include("farmers.urls"),
    ),
    path(
        "labour/",
        include("labour.urls"),
    ),
    path(
        "notifications/",
        include("notifications.urls"),
    ),
    path(
        "market/",
        include("market.urls"),
    ),
]
