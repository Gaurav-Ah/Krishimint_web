import uuid
from django.utils import timezone

from django.conf import settings
from django.db import models
from labour.models import Labour


class JobStatus(models.TextChoices):
    OPEN = "OPEN", "Open"
    IN_PROGRESS = "IN_PROGRESS", "In Progress"
    COMPLETED = "COMPLETED", "Completed"
    CANCELLED = "CANCELLED", "Cancelled"


class Job(models.Model):
    id = models.UUIDField(
        primary_key=True,
        default=uuid.uuid4,
        editable=False,
    )

    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="jobs",
    )
    job_image = models.ImageField(
        upload_to="jobs/",
        blank=True,
        null=True,
    )

    title = models.CharField(max_length=150)

    description = models.TextField()

    category = models.CharField(max_length=100)

    location = models.CharField(max_length=255)
    latitude = models.DecimalField(
        max_digits=10,
        decimal_places=7,
        null=True,
        blank=True,
    )

    longitude = models.DecimalField(
        max_digits=10,
        decimal_places=7,
        null=True,
        blank=True,
    )

    salary = models.DecimalField(
        max_digits=10,
        decimal_places=2,
    )

    workers_required = models.PositiveIntegerField()

    workers_hired = models.PositiveIntegerField(default=0)

    start_date = models.DateField()

    end_date = models.DateField()

    status = models.CharField(
        max_length=20,
        choices=JobStatus.choices,
        default=JobStatus.OPEN,
    )

    created_at = models.DateTimeField(auto_now_add=True)

    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["-created_at"]

    def __str__(self):
        return self.title
    
class ApplicationStatus(models.TextChoices):
    PENDING = "PENDING", "Pending"
    ACCEPTED = "ACCEPTED", "Accepted"
    REJECTED = "REJECTED", "Rejected"


class JobApplication(models.Model):
    id = models.UUIDField(
        primary_key=True,
        default=uuid.uuid4,
        editable=False,
    )

    job = models.ForeignKey(
        Job,
        on_delete=models.CASCADE,
        related_name="applications",
        db_index=True,
    )

    labour = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="applications",
        db_index=True,
    )

    status = models.CharField(
        max_length=20,
        choices=ApplicationStatus.choices,
        default=ApplicationStatus.PENDING,
        db_index=True,
    )

    applied_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ("job", "labour")
        ordering = ["-applied_at"]

    def __str__(self):
        return f"{self.labour.phone_number} -> {self.job.title}"


class WorkerRequest(models.Model):
    """Model representing a farmer's request to a labourer for a specific job.

    Status workflow:
    - PENDING: created by farmer, awaiting labour response.
    - ACCEPTED: labour accepted the request.
    - DECLINED: labour declined the request.
    - CANCELLED: farmer cancels before labour responds (optional).
    """

    class Status(models.TextChoices):
        PENDING = "PENDING", "Pending"
        ACCEPTED = "ACCEPTED", "Accepted"
        DECLINED = "DECLINED", "Declined"
        CANCELLED = "CANCELLED", "Cancelled"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    job = models.ForeignKey(Job, on_delete=models.CASCADE, related_name="worker_requests")
    farmer = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="issued_requests"
    )
    labour = models.ForeignKey(Labour, on_delete=models.CASCADE, related_name="incoming_requests")
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    created_at = models.DateTimeField(default=timezone.now)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        unique_together = ("job", "labour")
        ordering = ["-created_at"]

    def __str__(self):
        return f"Request {self.id} - Job: {self.job.title} - Labour: {self.labour.full_name} - {self.status}"