from rest_framework import serializers

from jobs.models import JobApplication
from jobs.serializers.job_serializer import JobSerializer


class MyApplicationSerializer(serializers.ModelSerializer):
    """
    Read-optimized serializer for the labour user's own applications.
    Nests the full Job object so the Flutter My Jobs screen can display
    title, salary, location, and status without additional requests.

    Kept separate from JobApplicationSerializer to avoid adding
    read-only overhead to the apply endpoint.
    """

    job = JobSerializer(read_only=True)

    class Meta:
        model = JobApplication
        fields = (
            "id",
            "job",
            "status",
            "applied_at",
        )
        read_only_fields = fields
