from rest_framework import serializers
from labour.models import Labour


class LabourSerializer(serializers.ModelSerializer):
    class Meta:
        model = Labour
        fields = "__all__"
        read_only_fields = (
            "id",
            "rating",
            "total_jobs",
            "created_at",
            "updated_at",
        )