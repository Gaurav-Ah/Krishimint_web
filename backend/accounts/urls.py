from django.urls import path
from .views import RegisterAPIView, SendOTPAPIView, VerifyOTPAPIView, CurrentUserAPIView
from .views import RegisterAPIView, VerifyOTPAPIView
from .views import RegisterAPIView, SendOTPAPIView
urlpatterns = [
    path(
        "register/",
        RegisterAPIView.as_view(),
    ),

    path(
        "send-otp/",
        SendOTPAPIView.as_view(),
    ),
    path(
    "verify-otp/",
    VerifyOTPAPIView.as_view(),
    ),
    path(
        "me/",
        CurrentUserAPIView.as_view(),
    ),
]