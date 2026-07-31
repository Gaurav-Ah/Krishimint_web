from rest_framework.permissions import IsAuthenticated
from rest_framework.views import APIView

from core.responses.api_response import APIResponse
from dashboard.services.dashboard_service import DashboardService
from jobs.serializers.job_serializer import JobSerializer
from labour.serializers.labour_serializer import LabourSerializer


class DashboardAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):

        dashboard = DashboardService.get_dashboard(request.user)

        return APIResponse.success(
            message="Dashboard fetched successfully",
            data={
                "stats": dashboard["stats"],
                "recent_jobs": JobSerializer(
                    dashboard["recent_jobs"],
                    many=True,
                ).data,
                "nearby_labour": LabourSerializer(
                    dashboard["nearby_labour"],
                    many=True,
                ).data,
            },
        )