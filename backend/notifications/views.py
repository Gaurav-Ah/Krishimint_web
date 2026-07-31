from rest_framework.permissions import IsAuthenticated
from rest_framework.views import APIView

from core.responses.api_response import APIResponse
from notifications.serializers.notification_serializer import NotificationSerializer
from notifications.services.notification_service import NotificationService


class NotificationAPIView(APIView):

    permission_classes = [IsAuthenticated]

    def get(self, request):

        notifications = NotificationService.list(request.user)

        serializer = NotificationSerializer(
            notifications,
            many=True,
        )

        return APIResponse.success(
            message="Notifications fetched successfully",
            data=serializer.data,
        )
