from django.utils.decorators import method_decorator
from django.views.decorators.csrf import csrf_exempt
from rest_framework import status
from rest_framework.views import APIView
from rest_framework.permissions import IsAuthenticated
from rest_framework.throttling import ScopedRateThrottle

from core.responses.api_response import APIResponse
from accounts.services.auth_service import AuthService
from accounts.serializers.auth_serializer import (
    RegisterSerializer,
    SendOTPSerializer,
    VerifyOTPSerializer,
    UserSerializer,
)


@method_decorator(csrf_exempt, name='dispatch')
class RegisterAPIView(APIView):

    def post(self, request):

        serializer = RegisterSerializer(data=request.data)

        if not serializer.is_valid():
            return APIResponse.error(
                message="Validation Error",
                errors=serializer.errors,
                status_code=status.HTTP_400_BAD_REQUEST,
            )

        user = AuthService.register(serializer.validated_data)

        return APIResponse.success(
            message="User registered successfully",
            data={
                "id": str(user.id),
                "phone_number": user.phone_number,
                "role": user.role,
            },
            status_code=status.HTTP_201_CREATED,
        )


@method_decorator(csrf_exempt, name='dispatch')
class SendOTPAPIView(APIView):
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = "otp"

    def post(self, request):

        serializer = SendOTPSerializer(data=request.data)

        if not serializer.is_valid():
            return APIResponse.error(
                message="Validation Error",
                errors=serializer.errors,
            )

        result = AuthService.send_otp(
            serializer.validated_data["phone_number"]
        )

        payload = {"demo_otp": result["demo_otp"]} if isinstance(result, dict) and "demo_otp" in result else None
        return APIResponse.success(
            message="OTP sent successfully",
            data=payload,
        )
    

@method_decorator(csrf_exempt, name='dispatch')
class VerifyOTPAPIView(APIView):
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = "otp"

    def post(self, request):

        serializer = VerifyOTPSerializer(data=request.data)

        if not serializer.is_valid():
            return APIResponse.error(
                message="Validation Error",
                errors=serializer.errors,
            )

        result = AuthService.verify_otp(
            serializer.validated_data["phone_number"],
            serializer.validated_data["otp"],
            role=serializer.validated_data.get("role", "farmer"),
        )

        if result is None:
            return APIResponse.error(
                message="Invalid OTP",
            )

        return APIResponse.success(
            message="OTP Verified",
            data={
                "access": result["access"],
                "refresh": result["refresh"],
                "user": {
                    "id": str(result["user"].id),
                    "phone_number": result["user"].phone_number,
                    "role": result["user"].role,
                },
            }, 
        )
    
class CurrentUserAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        serializer = UserSerializer(request.user)

        return APIResponse.success(
            message="User fetched successfully",
            data=serializer.data,
        )