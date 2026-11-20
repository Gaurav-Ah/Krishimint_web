from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView
from .serializers import VoiceInput
from .service import dispatch, failure


class VoiceFormView(APIView):
    permission_classes = [IsAuthenticated]

    def handle_exception(self, exc):
        response = super().handle_exception(exc)
        response.data = failure('request_failed', 'Authentication or request validation failed.')
        response['Cache-Control'] = 'no-store'
        return response

    def post(self, request):
        serializer = VoiceInput(data=request.data)
        if not serializer.is_valid():
            body = failure('invalid_request', 'Invalid voice request.')
            body['error']['details'] = serializer.errors
            return Response(body, status=400)
        body, status = dispatch(request.user, serializer.validated_data)
        return Response(body, status=status, headers={'Cache-Control': 'no-store'})
