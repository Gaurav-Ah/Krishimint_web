from rest_framework import serializers
from jobs.models import WorkerRequest
from labour.models import Labour

from jobs.models import Job


class JobSerializer(serializers.ModelSerializer):
    # Read-only computed fields — no migration required.
    farmer_name = serializers.SerializerMethodField()
    farmer_phone = serializers.SerializerMethodField()

    def get_farmer_name(self, obj):
        """
        Return the farmer's full name from their profile.
        Falls back to phone_number if the farmer profile does not exist.
        """
        try:
            return obj.created_by.farmer_profile.full_name
        except Exception:
            return obj.created_by.phone_number

    def get_farmer_phone(self, obj):
        """
        Return the farmer's phone number directly from the User model.
        """
        return obj.created_by.phone_number

    class Meta:
        model = Job
        fields = "__all__"
        read_only_fields = (
            "id",
            "created_by",
            "workers_hired",
            "status",
            "created_at",
            "updated_at",
        )


class WorkerRequestSerializer(serializers.ModelSerializer):
    labour_full_name = serializers.CharField(source='labour.full_name', read_only=True)
    farmer_name = serializers.CharField(source='farmer.username', read_only=True)
    job_title = serializers.CharField(source='job.title', read_only=True)

    class Meta:
        model = WorkerRequest
        fields = (
            'id', 'job', 'labour', 'farmer', 'status', 'created_at', 'updated_at',
            'labour_full_name', 'farmer_name', 'job_title',
        )
        read_only_fields = (
            'id', 'status', 'created_at', 'updated_at', 'farmer_name', 'labour_full_name', 'job_title'
        )
