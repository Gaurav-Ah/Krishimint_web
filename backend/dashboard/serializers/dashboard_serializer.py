from rest_framework import serializers
from jobs.serializers.job_serializer import JobSerializer


class DashboardSerializer(serializers.Serializer):

    active_jobs = serializers.IntegerField()

    completed_jobs = serializers.IntegerField()

    recent_jobs = JobSerializer(many=True)