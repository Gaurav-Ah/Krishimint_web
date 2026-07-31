import uuid
from django.conf import settings
from django.db import models


class Labour(models.Model):
    id = models.UUIDField(
        primary_key=True,
        default=uuid.uuid4,
        editable=False,
    )

    user = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="labour_profile",
    )
    profile_image = models.ImageField(
        upload_to="profiles/labour/",
        blank=True,
        null=True,
    )

    full_name = models.CharField(max_length=150)

    age = models.PositiveIntegerField()

    experience = models.PositiveIntegerField(
        help_text="Years of experience"
    )

    daily_wage = models.DecimalField(
        max_digits=10,
        decimal_places=2,
    )

    skills = models.TextField()

    available = models.BooleanField(default=True)
    is_online = models.BooleanField(default=False)

    last_seen = models.DateTimeField(
        auto_now=True,
    )

    rating = models.FloatField(default=5.0)

    total_jobs = models.PositiveIntegerField(default=0)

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

    profile_photo = models.ImageField(
        upload_to="labour/",
        null=True,
        blank=True,
    )

    created_at = models.DateTimeField(auto_now_add=True)

    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return self.full_name