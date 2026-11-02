from django.urls import path,include

urlpatterns = [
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