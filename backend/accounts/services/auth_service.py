import logging
import requests
from django.conf import settings
from rest_framework_simplejwt.tokens import RefreshToken

from accounts.models import User
from accounts.repositories.auth_repository import AuthRepository
from core.utils.otp import generate_otp

logger = logging.getLogger(__name__)


class AuthService:

    @staticmethod
    def register(validated_data):
        return AuthRepository.create_user(validated_data)

    @staticmethod
    def send_otp(phone_number: str) -> dict:
        otp = generate_otp()
        AuthRepository.create_otp(phone_number=phone_number, otp=otp)

        provider = getattr(settings, "OTP_PROVIDER", "demo").lower()

        if provider == "fast2sms" and settings.FAST2SMS_API_KEY:
            try:
                requests.post(
                    "https://www.fast2sms.com/dev/bulkV2",
                    headers={"authorization": settings.FAST2SMS_API_KEY},
                    json={"route": "otp", "variables_values": otp, "numbers": phone_number},
                    timeout=8,
                )
            except Exception as exc:
                logger.warning("Fast2SMS OTP delivery failed: %s", exc)
            return {"sent": True}
        elif provider == "twilio" and settings.TWILIO_ACCOUNT_SID and settings.TWILIO_AUTH_TOKEN:
            try:
                requests.post(
                    f"https://api.twilio.com/2010-04-01/Accounts/{settings.TWILIO_ACCOUNT_SID}/Messages.json",
                    auth=(settings.TWILIO_ACCOUNT_SID, settings.TWILIO_AUTH_TOKEN),
                    data={
                        "From": settings.TWILIO_FROM_NUMBER,
                        "To": phone_number,
                        "Body": f"Your KrishiMint verification code is {otp}.",
                    },
                    timeout=8,
                )
            except Exception as exc:
                logger.warning("Twilio OTP delivery failed: %s", exc)
            return {"sent": True}
        elif provider == "demo":
            logger.info("DEMO OTP generated for %s", phone_number)
            return {"sent": True, "demo_otp": otp}
        else:
            if settings.DEBUG:
                logger.info("DEV OTP for %s: %s", phone_number, otp)
            else:
                logger.info("OTP generated for %s via %s provider.", phone_number, provider)
            return {"sent": True}

    @staticmethod
    def verify_otp(phone_number: str, otp: str, role: str = "farmer"):
        otp_obj = AuthRepository.verify_otp(phone_number, otp)
        if otp_obj is None:
            return None

        otp_obj.is_verified = True
        otp_obj.save()

        user = AuthRepository.get_user(phone_number)
        if user is None:
            safe_role = role if role in ("farmer", "labour") else "farmer"
            user = User.objects.create_user(
                phone_number=phone_number,
                username=phone_number,
                password=None,
                role=safe_role,
            )

        refresh = RefreshToken.for_user(user)
        return {
            "user": user,
            "access": str(refresh.access_token),
            "refresh": str(refresh),
        }
