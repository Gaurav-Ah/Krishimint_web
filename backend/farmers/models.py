import uuid

from django.conf import settings
from django.db import models


class Farmer(models.Model):
    id = models.UUIDField(
        primary_key=True,
        default=uuid.uuid4,
        editable=False,
    )

    user = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="farmer_profile",
    )
    profile_image = models.ImageField(
        upload_to="profiles/farmers/",
        blank=True,
        null=True,
    )

    full_name = models.CharField(max_length=150)

    village = models.CharField(max_length=150)

    district = models.CharField(max_length=150)

    state = models.CharField(max_length=150)

    pincode = models.CharField(max_length=10)

    farm_area = models.DecimalField(
        max_digits=6,
        decimal_places=2,
    )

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

    created_at = models.DateTimeField(auto_now_add=True)

    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return self.full_name