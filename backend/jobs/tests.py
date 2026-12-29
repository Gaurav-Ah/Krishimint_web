from datetime import date
from django.test import TestCase
from rest_framework.test import APIClient
from accounts.models import User
from farmers.models import Farmer
from jobs.models import Job, JobApplication
from labour.models import Labour


class JobOwnershipAuthorizationTests(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.owner_user = User.objects.create_user(phone_number="9000000001", username="owner", role="farmer")
        self.other_user = User.objects.create_user(phone_number="9000000002", username="other", role="farmer")
        self.labour_user = User.objects.create_user(phone_number="9000000003", username="labour", role="labour")

        Farmer.objects.create(
            user=self.owner_user, full_name="Owner Farmer", village="Niphad",
            district="Nashik", state="Maharashtra", pincode="422303", farm_area=4.0,
        )
        self.labour = Labour.objects.create(
            user=self.labour_user, full_name="Worker", age=28,
            experience=3, daily_wage=500, skills="Harvesting",
        )

        self.job = Job.objects.create(
            created_by=self.owner_user,
            title="Harvesting Help",
            description="Seasonal harvesting",
            category="harvesting",
            location="Nashik",
            salary=500,
            start_date=date.today(),
            end_date=date.today(),
            workers_required=2,
        )
        self.application = JobApplication.objects.create(job=self.job, labour=self.labour_user)

    def test_non_owner_cannot_view_accept_or_reject_applications(self):
        self.client.force_authenticate(user=self.other_user)
        self.assertEqual(self.client.get(f"/api/v1/jobs/{self.job.id}/applications/").status_code, 403)
        self.assertEqual(self.client.post(f"/api/v1/jobs/applications/{self.application.id}/accept/").status_code, 403)
        self.assertEqual(self.client.post(f"/api/v1/jobs/applications/{self.application.id}/reject/").status_code, 403)

    def test_owner_can_reject_application(self):
        self.client.force_authenticate(user=self.owner_user)
        res = self.client.post(f"/api/v1/jobs/applications/{self.application.id}/reject/")
        self.assertEqual(res.status_code, 200)
        self.application.refresh_from_db()
        self.assertEqual(self.application.status, "REJECTED")
