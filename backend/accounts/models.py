
# Create your models here.
from django.contrib.auth.models import AbstractUser
from django.db import models


class User(AbstractUser):
    FARMER = "farmer"
    LABOUR = "labour"

    ROLE_CHOICES = [
        (FARMER, "Farmer"),
        (LABOUR, "Labour"),
    ]

    phone_number = models.CharField(max_length=15, unique=True)
    role = models.CharField(max_length=20, choices=ROLE_CHOICES)

    username = models.CharField(max_length=150, unique=True)

    REQUIRED_FIELDS = ["phone_number", "role", "email"]

    def __str__(self):
        return self.phone_number

from django.utils import timezone
from datetime import timedelta
from core.models import BaseModel


class OTP(BaseModel):
    phone_number = models.CharField(max_length=15)

    otp = models.CharField(max_length=6)

    expires_at = models.DateTimeField()

    is_verified = models.BooleanField(default=False)

    def save(self, *args, **kwargs):
        if not self.expires_at:
            self.expires_at = timezone.now() + timedelta(minutes=5)
        super().save(*args, **kwargs)

    def __str__(self):
        return f"{self.phone_number} - {self.otp}"