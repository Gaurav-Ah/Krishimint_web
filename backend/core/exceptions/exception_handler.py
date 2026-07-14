from rest_framework.views import exception_handler

from core.responses.api_response import APIResponse


def custom_exception_handler(exc, context):

    response = exception_handler(exc, context)

    if response is None:
        return response

    response.data = {
        "success": False,
        "message": "Request Failed",
        "errors": response.data,
    }

    return response