from rest_framework.permissions import BasePermission


class IsJobOwner(BasePermission):
    """
    Only the creator of the job can modify or delete it.
    """

    def has_object_permission(self, request, view, obj):
        return obj.created_by == request.user