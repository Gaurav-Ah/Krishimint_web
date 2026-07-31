from django.urls import path

from .views import FarmerProfileAPIView

urlpatterns = [
    path(
        "profile/",
        FarmerProfileAPIView.as_view(),
        name="farmer-profile",
    ),
]