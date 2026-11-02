from rest_framework.permissions import SAFE_METHODS, BasePermission


class IsJobOwner(BasePermission):
    """
    Allow any authenticated user to view the job (GET, HEAD, OPTIONS).
    Only the creator of the job can modify (PUT/PATCH) or delete it.
    """

    def has_object_permission(self, request, view, obj):
        if request.method in SAFE_METHODS:
            return True
        return obj.created_by == request.user