from django.urls import path
from rest_framework_simplejwt.views import TokenRefreshView
from .views import RegisterAPIView, SendOTPAPIView, VerifyOTPAPIView, CurrentUserAPIView

urlpatterns = [
    path("register/", RegisterAPIView.as_view(), name="auth-register"),
    path("send-otp/", SendOTPAPIView.as_view(), name="auth-send-otp"),
    path("verify-otp/", VerifyOTPAPIView.as_view(), name="auth-verify-otp"),
    path("refresh/", TokenRefreshView.as_view(), name="auth-token-refresh"),
    path("me/", CurrentUserAPIView.as_view(), name="auth-me"),
]
