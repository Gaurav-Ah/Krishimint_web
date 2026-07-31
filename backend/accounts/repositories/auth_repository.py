from accounts.models import User
from accounts.models import OTP
from django.utils import timezone

class AuthRepository:

    @staticmethod
    def create_user(validated_data):
        return User.objects.create_user(**validated_data)

    @staticmethod
    def create_otp(phone_number, otp):
        return OTP.objects.create(
            phone_number=phone_number,
            otp=otp,
        )

    @staticmethod
    def get_latest_otp(phone_number):
        return OTP.objects.filter(
            phone_number=phone_number
        ).order_by("-created_at").first()
    
    @staticmethod
    def verify_otp(phone_number, otp):
        return OTP.objects.filter(
            phone_number=phone_number,
            otp=otp,
            expires_at__gt=timezone.now(),
            is_verified=False,
        ).order_by("-created_at").first()


    @staticmethod
    def get_user(phone_number):
        return User.objects.filter(phone_number=phone_number).first()