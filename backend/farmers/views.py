from django.shortcuts import render

# Create your views here.
from rest_framework.permissions import IsAuthenticated
from rest_framework.views import APIView

from core.responses.api_response import APIResponse
from farmers.serializers.farmer_serializer import FarmerSerializer
from farmers.services.farmer_service import FarmerService


class FarmerProfileAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        farmer = FarmerService.profile(request.user)

        if farmer is None:
            return APIResponse.error(message="Profile not found")

        return APIResponse.success(
            message="Profile fetched successfully",
            data=FarmerSerializer(farmer).data,
        )

    def post(self, request):

        if FarmerService.profile(request.user):
            return APIResponse.error(
                message="Profile already exists"
            )

        serializer = FarmerSerializer(data=request.data)

        if not serializer.is_valid():
            return APIResponse.error(
                message="Validation Error",
                errors=serializer.errors,
            )

        farmer = FarmerService.create(
            request.user,
            serializer.validated_data,
        )

        return APIResponse.success(
            message="Profile created successfully",
            data=FarmerSerializer(farmer).data,
        )

    def put(self, request):

        farmer = FarmerService.profile(request.user)

        if farmer is None:
            return APIResponse.error(
                message="Profile not found"
            )

        serializer = FarmerSerializer(
            farmer,
            data=request.data,
            partial=True,
        )

        if not serializer.is_valid():
            return APIResponse.error(
                message="Validation Error",
                errors=serializer.errors,
            )

        farmer = FarmerService.update(
            farmer,
            serializer.validated_data,
        )

        return APIResponse.success(
            message="Profile updated successfully",
            data=FarmerSerializer(farmer).data,
        )

    def delete(self, request):

        farmer = FarmerService.profile(request.user)

        if farmer is None:
            return APIResponse.error(
                message="Profile not found"
            )

        FarmerService.delete(farmer)

        return APIResponse.success(
            message="Profile deleted successfully"
        )