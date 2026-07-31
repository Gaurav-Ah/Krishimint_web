from rest_framework.exceptions import APIException


class BadRequestException(APIException):
    status_code = 400
    default_detail = "Bad Request"


class NotFoundException(APIException):
    status_code = 404
    default_detail = "Resource Not Found"


class ForbiddenException(APIException):
    status_code = 403
    default_detail = "Permission Denied"