from rest_framework import serializers
from labour.models import Labour


class LabourSerializer(serializers.ModelSerializer):
    class Meta:
        model = Labour
        fields = "__all__"
        read_only_fields = (
            "id",
            "user",
            "rating",
            "total_jobs",
            "created_at",
            "updated_at",
        )

class UpdateLocationSerializer(serializers.Serializer):
    latitude = serializers.DecimalField(
        max_digits=10,
        decimal_places=7
    )

    longitude = serializers.DecimalField(
        max_digits=10,
        decimal_places=7
    )

    is_online = serializers.BooleanField()       