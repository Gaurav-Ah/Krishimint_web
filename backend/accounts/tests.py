from django.test import TestCase
from rest_framework.test import APIClient
from accounts.models import OTP, User
from core.utils.otp import generate_otp


class AccountsSecurityTests(TestCase):
    def setUp(self):
        self.client = APIClient()

    def test_otp_is_six_digits(self):
        otp = generate_otp()
        self.assertEqual(len(otp), 6)
        self.assertTrue(otp.isdigit())

    def test_verify_otp_respects_role_and_refreshes_jwt(self):
        send_res = self.client.post("/api/v1/auth/send-otp/", {"phone_number": "9876543210"}, format="json")
        self.assertEqual(send_res.status_code, 200)

        otp_record = OTP.objects.filter(phone_number="9876543210").latest("created_at")
        verify_res = self.client.post(
            "/api/v1/auth/verify-otp/",
            {"phone_number": "9876543210", "otp": otp_record.otp, "role": "labour"},
            format="json",
        )
        self.assertEqual(verify_res.status_code, 200)
        data = verify_res.json()["data"]
        self.assertEqual(data["user"]["role"], "labour")

        refresh_res = self.client.post(
            "/api/v1/auth/refresh/",
            {"refresh": data["refresh"]},
            format="json",
        )
        self.assertEqual(refresh_res.status_code, 200)
        self.assertIn("access", refresh_res.json())
