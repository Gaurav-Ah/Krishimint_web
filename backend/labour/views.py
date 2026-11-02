from rest_framework.permissions import IsAuthenticated
from rest_framework.views import APIView

from core.responses.api_response import APIResponse
from labour.serializers.labour_serializer import LabourSerializer
from labour.services.profile_service import LabourProfileService
from labour.services.search_service import LabourSearchService
from labour.services.nearby_service import NearbyLabourService
from labour.services.labour_service import LabourService
from labour.serializers.labour_serializer import UpdateLocationSerializer
from rest_framework.response import Response

class LabourProfileAPIView(APIView):

    permission_classes = [IsAuthenticated]

    def get(self, request):

        labour = LabourProfileService.profile(request.user)

        if labour is None:
            return APIResponse.error(
                message="Profile not found"
            )

        return APIResponse.success(
            message="Profile fetched successfully",
            data=LabourSerializer(labour).data,
        )

    def post(self, request):

        if LabourProfileService.profile(request.user):
            return APIResponse.error(
                message="Profile already exists"
            )

        serializer = LabourSerializer(data=request.data)

        if not serializer.is_valid():
            return APIResponse.error(
                message="Validation Error",
                errors=serializer.errors,
            )

        labour = LabourProfileService.create(
            request.user,
            serializer.validated_data,
)

        return APIResponse.success(
            message="Profile created successfully",
            data=LabourSerializer(labour).data,
        )

    def put(self, request):

        labour = LabourProfileService.profile(request.user)

        if labour is None:
            return APIResponse.error(
                message="Profile not found"
            )

        serializer = LabourSerializer(
            labour,
            data=request.data,
            partial=True,
        )

        if not serializer.is_valid():
            return APIResponse.error(
                message="Validation Error",
                errors=serializer.errors,
            )

        labour = LabourProfileService.update(
            labour,
            serializer.validated_data,
        )

        return APIResponse.success(
            message="Profile updated successfully",
            data=LabourSerializer(labour).data,
        )

    def delete(self, request):

        labour = LabourProfileService.profile(request.user)

        if labour is None:
            return APIResponse.error(
                message="Profile not found"
            )

        LabourProfileService.delete(labour)

        return APIResponse.success(
            message="Profile deleted successfully"
        )
    
class LabourSearchAPIView(APIView):

    permission_classes = [IsAuthenticated]

    def get(self, request):

        labour = LabourSearchService.search(request)

        serializer = LabourSerializer(
            labour,
            many=True,
        )

        return APIResponse.success(
            message="Labour fetched successfully",
            data=serializer.data,
        )
    
class NearbyLabourAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        try:
            lat = float(request.GET.get("lat"))
            lng = float(request.GET.get("lng"))
            radius = float(request.GET.get("radius", 10))
        except (TypeError, ValueError):
            return APIResponse.error(
                message="Missing or invalid query parameters: 'lat', 'lng', and optional 'radius' must be numbers"
            )

        if not (-90.0 <= lat <= 90.0 and -180.0 <= lng <= 180.0):
            return APIResponse.error(
                message="Coordinates out of valid range (latitude: -90..90, longitude: -180..180)"
            )

        radius = max(1.0, min(100.0, radius))

        nearby = NearbyLabourService.nearby(
            lat,
            lng,
            radius,
        )

        data = []
        for item in nearby:
            serializer = LabourSerializer(item["labour"])
            labour_data = serializer.data
            labour_data["distance"] = item["distance"]
            data.append(labour_data)

        return APIResponse.success(
            message="Nearby labour fetched successfully",
            data=data,
        )


class UpdateLocationAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = UpdateLocationSerializer(data=request.data)

        if not serializer.is_valid():
            return APIResponse.error(
                message="Validation Error",
                errors=serializer.errors,
            )

        LabourService.update_location(
            request.user,
            serializer.validated_data["latitude"],
            serializer.validated_data["longitude"],
            serializer.validated_data["is_online"],
        )

        return APIResponse.success(
            message="Location Updated",
            data=serializer.data,
        )