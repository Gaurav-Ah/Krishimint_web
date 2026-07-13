from unittest import result

from rest_framework import status
from rest_framework.views import APIView

from core.responses.api_response import APIResponse
from rest_framework.permissions import IsAuthenticated
from accounts.serializers.auth_serializer import UserSerializer

from accounts.serializers.auth_serializer import RegisterSerializer
from accounts.services.auth_service import AuthService
from accounts.serializers.auth_serializer import (
    RegisterSerializer,
    SendOTPSerializer,
    VerifyOTPSerializer,
)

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

class SendOTPAPIView(APIView):

    def post(self, request):

        serializer = SendOTPSerializer(data=request.data)

        if not serializer.is_valid():
            return APIResponse.error(
                message="Validation Error",
                errors=serializer.errors,
            )

        AuthService.send_otp(
            serializer.validated_data["phone_number"]
        )

        return APIResponse.success(
            message="OTP sent successfully"
        )
    
class VerifyOTPAPIView(APIView):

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