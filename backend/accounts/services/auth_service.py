from accounts.repositories.auth_repository import AuthRepository
from core.utils.otp import generate_otp
from accounts.models import User
from rest_framework_simplejwt.tokens import RefreshToken

class AuthService:

    @staticmethod
    def register(validated_data):
        return AuthRepository.create_user(validated_data)

    @staticmethod
    def send_otp(phone_number):

        otp = generate_otp()

        AuthRepository.create_otp(
            phone_number=phone_number,
            otp=otp,
        )

        print("=" * 50)
        print(f"OTP for {phone_number}: {otp}")
        print("=" * 50)

        return True
    
    @staticmethod
    def verify_otp(phone_number, otp):

        otp_obj = AuthRepository.verify_otp(phone_number, otp)

        if otp_obj is None:
            return None

        otp_obj.is_verified = True
        otp_obj.save()

        user = AuthRepository.get_user(phone_number)

        if user is None:
            user = User.objects.create_user(
                phone_number=phone_number,
                username=phone_number,
                password=None,
                role="farmer",
            )

        refresh = RefreshToken.for_user(user)

        return {
            "user": user,
            "access": str(refresh.access_token),
            "refresh": str(refresh),
}