from rest_framework import serializers

from jobs.models import JobApplication


class JobApplicationSerializer(serializers.ModelSerializer):
    class Meta:
        model = JobApplication
        fields = "__all__"
        read_only_fields = (
            "id",
            "labour",
            "status",
            "applied_at",
        )