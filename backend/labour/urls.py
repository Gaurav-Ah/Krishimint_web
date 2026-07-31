from django.urls import path

from .views import LabourProfileAPIView,LabourSearchAPIView, NearbyLabourAPIView, UpdateLocationAPIView

urlpatterns = [
    path(
        "profile/",
        LabourProfileAPIView.as_view(),
        name="labour-profile",
    ),
    path(
        "search/",
        LabourSearchAPIView.as_view(),
    ),
    path(
        "nearby/",
        NearbyLabourAPIView.as_view(),
    ),
    path(
        "location/",
        UpdateLocationAPIView.as_view(),
        name="update-location",
    ),
]