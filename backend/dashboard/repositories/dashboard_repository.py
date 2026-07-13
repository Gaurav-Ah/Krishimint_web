from jobs.models import Job, JobStatus
from labour.models import Labour


class DashboardRepository:

    @staticmethod
    def active_jobs(user):
        return Job.objects.filter(
            created_by=user,
            status=JobStatus.OPEN,
        ).count()

    @staticmethod
    def completed_jobs(user):
        return Job.objects.filter(
            created_by=user,
            status=JobStatus.COMPLETED,
        ).count()

    @staticmethod
    def total_workers():
        return Labour.objects.filter(
            available=True,
        ).count()

    @staticmethod
    def recent_jobs(user):
        return Job.objects.filter(
            created_by=user,
        ).order_by("-created_at")[:5]

    @staticmethod
    def nearby_labour(limit=10):
        return Labour.objects.filter(
            available=True,
        )[:limit]