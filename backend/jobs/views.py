from django.db import models, transaction
from django.shortcuts import get_object_or_404
from rest_framework import status
from rest_framework.permissions import IsAuthenticated
from rest_framework.views import APIView

from core.responses.api_response import APIResponse
from jobs.models import WorkerRequest
from jobs.permissions import IsJobOwner
from jobs.serializers.application_serializer import JobApplicationSerializer
from jobs.serializers.job_serializer import JobSerializer, WorkerRequestSerializer
from jobs.serializers.my_application_serializer import MyApplicationSerializer
from jobs.services.application_service import ApplicationService
from jobs.services.job_service import JobService
from labour.models import Labour
from labour.services.nearby_service import NearbyLabourService



class JobAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        jobs = JobService.list_jobs(request.user)

        serializer = JobSerializer(
            jobs,
            many=True,
        )

        return APIResponse.success(
            message="Jobs fetched successfully",
            data=serializer.data,
        )

    def post(self, request):
        serializer = JobSerializer(data=request.data)

        if not serializer.is_valid():
            return APIResponse.error(
                message="Validation Error",
                errors=serializer.errors,
            )

        job = JobService.create_job(
            request.user,
            serializer.validated_data,
        )

        return APIResponse.success(
            message="Job created successfully",
            data=JobSerializer(job).data,
        )


class JobDetailAPIView(APIView):
    permission_classes = [IsAuthenticated, IsJobOwner]

    def get(self, request, job_id):
        job = JobService.get_job(job_id)

        if job is None:
            return APIResponse.error(message="Job not found")

        # No ownership check on GET — any authenticated user can view a job.
        return APIResponse.success(
            message="Job fetched successfully",
            data=JobSerializer(job).data,
        )

    def put(self, request, job_id):
        job = JobService.get_job(job_id)
        

        if job is None:
            return APIResponse.error(message="Job not found")
        self.check_object_permissions(request, job)
        serializer = JobSerializer(
            job,
            data=request.data,
            partial=True,
        )

        if not serializer.is_valid():
            return APIResponse.error(
                message="Validation Error",
                errors=serializer.errors,
            )

        updated_job = JobService.update_job(
            job,
            serializer.validated_data,
        )

        return APIResponse.success(
            message="Job updated successfully",
            data=JobSerializer(updated_job).data,
        )

    def delete(self, request, job_id):
        job = JobService.get_job(job_id)

        if job is None:
            return APIResponse.error(message="Job not found")
        
        self.check_object_permissions(request, job)

        JobService.delete_job(job)

        return APIResponse.success(
            message="Job deleted successfully",
        )
    
class ApplyJobAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request, job_id):

        job = JobService.get_job(job_id)

        if job is None:
            return APIResponse.error(message="Job not found")

        # Ensure Labour profile exists for the authenticated user
        from labour.models import Labour
        labour, _ = Labour.objects.get_or_create(
            user=request.user,
            defaults={
                "full_name": request.user.username or f"Worker {str(request.user.phone_number)[-4:]}",
                "age": 25,
                "experience": 1,
                "daily_wage": 500.0,
                "skills": "General Labour",
            },
        )
        if request.user.role != "labour":
            request.user.role = "labour"
            request.user.save(update_fields=["role"])

        try:
            application = ApplicationService.apply(
                job,
                request.user,
            )
        except Exception as e:
            return APIResponse.error(message=str(e))

        return APIResponse.success(
            message="Applied successfully",
            data=JobApplicationSerializer(application).data,
        )

class JobApplicationsAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request, job_id):
        job = JobService.get_job(job_id)
        if job is None:
            return APIResponse.error(message="Job not found", status_code=status.HTTP_404_NOT_FOUND)
        if job.created_by != request.user:
            return APIResponse.error(message="Not authorized to view applications for this job", status_code=status.HTTP_403_FORBIDDEN)

        applications = ApplicationService.get_applications(job)
        serializer = JobApplicationSerializer(applications, many=True)
        return APIResponse.success(message="Applications fetched successfully", data=serializer.data)


class AcceptApplicationAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request, application_id):
        application = ApplicationService.get_application(application_id)
        if application is None:
            return APIResponse.error(message="Application not found", status_code=status.HTTP_404_NOT_FOUND)
        if application.job.created_by != request.user:
            return APIResponse.error(message="Not authorized to accept this application", status_code=status.HTTP_403_FORBIDDEN)

        application = ApplicationService.accept(application)
        return APIResponse.success(message="Application accepted", data=JobApplicationSerializer(application).data)


class RejectApplicationAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request, application_id):
        application = ApplicationService.get_application(application_id)
        if application is None:
            return APIResponse.error(message="Application not found", status_code=status.HTTP_404_NOT_FOUND)
        if application.job.created_by != request.user:
            return APIResponse.error(message="Not authorized to reject this application", status_code=status.HTTP_403_FORBIDDEN)

        application = ApplicationService.reject(application)
        return APIResponse.success(message="Application rejected", data=JobApplicationSerializer(application).data)


class MyApplicationsAPIView(APIView):
    """
    Returns all job applications submitted by the authenticated labour user,
    ordered by most recent first, with the full job object nested inline.
    """

    permission_classes = [IsAuthenticated]

    def get(self, request):
        applications = ApplicationService.get_my_applications(request.user)

        serializer = MyApplicationSerializer(
            applications,
            many=True,
        )

        return APIResponse.success(
            message="Applications fetched successfully",
            data=serializer.data,
        )

# New endpoint for labour to fetch all open jobs regardless of creator
class NearbyWorkersAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request, job_id):
        job = JobService.get_job(job_id)
        if job is None:
            return APIResponse.error(message="Job not found")
        lat = float(job.latitude) if job.latitude is not None else None
        lng = float(job.longitude) if job.longitude is not None else None
        if lat is None or lng is None:
            return APIResponse.error(message="Job location not set")

        try:
            radius = float(request.GET.get("radius", 5))
            if radius <= 0:
                radius = 5.0
            radius = min(radius, 100.0)
        except (ValueError, TypeError):
            radius = 5.0

        # Use the MatchingService for weighted scoring
        from jobs.services.matching_service import MatchingService
        matches = MatchingService.match_job(job, radius_km=radius)
        data = []
        for m in matches:
            labour = m["labour"]
            data.append({
                "id": str(labour.id),
                "full_name": labour.full_name,
                "name": labour.full_name,
                "distance": round(m["distance"], 1),
                "latitude": float(labour.latitude),
                "longitude": float(labour.longitude),
                "skills": labour.skills,
                "rating": labour.rating,
                "available": labour.available,
                "daily_wage": float(labour.daily_wage) if labour.daily_wage is not None else 0.0,
                "experience": labour.experience,
                "score": m["score"],
                "reasons": m["reasons"],
            })
        return APIResponse.success(message="Nearby workers fetched", data=data)

class AllOpenJobsAPIView(APIView):
    permission_classes = [IsUserAuthenticated] if 'IsUserAuthenticated' in globals() else [IsAuthenticated]

    def get(self, request):
        from jobs.repositories.job_repository import JobRepository
        open_jobs = JobRepository.get_all_open_jobs()
        serializer = JobSerializer(open_jobs, many=True)
        return APIResponse.success(
            message="Open jobs fetched successfully",
            data=serializer.data,
        )
class CreateWorkerRequestAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request, job_id):
        job = JobService.get_job(job_id)
        if job is None:
            return APIResponse.error(message="Job not found")
        if job.created_by != request.user:
            return APIResponse.error(message="Only the job owner can request a worker")
        labour_id = request.data.get('labour') or request.data.get('labourer_id') or request.data.get('labour_id')
        if not labour_id:
            return APIResponse.error(message="Labour ID required")
        try:
            labour = Labour.objects.get(id=labour_id)
        except (Labour.DoesNotExist, ValueError):
            return APIResponse.error(message="Labour not found")
        if WorkerRequest.objects.filter(job=job, labour=labour).exists():
            return APIResponse.error(message="Request already exists for this labour and job")
        wr = WorkerRequest.objects.create(job=job, farmer=request.user, labour=labour)
        serializer = WorkerRequestSerializer(wr)
        return APIResponse.success(message="Worker request created", data=serializer.data)


class ListFarmerWorkerRequestsAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        requests = WorkerRequest.objects.filter(farmer=request.user)
        serializer = WorkerRequestSerializer(requests, many=True)
        return APIResponse.success(message="Worker requests fetched", data=serializer.data)


class ListLabourWorkerRequestsAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        from labour.models import Labour
        labour_profile, _ = Labour.objects.get_or_create(
            user=request.user,
            defaults={
                "full_name": request.user.username or f"Worker {str(request.user.phone_number)[-4:]}",
                "age": 25,
                "experience": 1,
                "daily_wage": 500.0,
                "skills": "General Labour",
            },
        )
        requests = WorkerRequest.objects.filter(labour=labour_profile)
        serializer = WorkerRequestSerializer(requests, many=True)
        return APIResponse.success(message="Incoming worker requests fetched", data=serializer.data)


class AcceptWorkerRequestAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request, request_id):
        try:
            wr = WorkerRequest.objects.get(id=request_id)
        except WorkerRequest.DoesNotExist:
            return APIResponse.error(message="Worker request not found")
        try:
            labour_profile = Labour.objects.get(user=request.user)
        except Labour.DoesNotExist:
            return APIResponse.error(message="Labour profile not found")
        if wr.labour != labour_profile:
            return APIResponse.error(message="Not authorized to accept this request")
        with transaction.atomic():
            wr = WorkerRequest.objects.select_for_update().get(id=request_id)
            if wr.status != WorkerRequest.Status.PENDING:
                return APIResponse.error(message="Cannot accept a non-pending request")
            job = wr.job.__class__.objects.select_for_update().get(id=wr.job_id)
            if job.workers_hired >= job.workers_required:
                return APIResponse.error(message="Job already has all required workers")
            wr.status = WorkerRequest.Status.ACCEPTED
            wr.save(update_fields=["status"])
            job.workers_hired = models.F("workers_hired") + 1
            job.save(update_fields=["workers_hired"])
        serializer = WorkerRequestSerializer(wr)
        return APIResponse.success(message="Request accepted", data=serializer.data)


class DeclineWorkerRequestAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request, request_id):
        try:
            wr = WorkerRequest.objects.get(id=request_id)
        except WorkerRequest.DoesNotExist:
            return APIResponse.error(message="Worker request not found")
        try:
            labour_profile = Labour.objects.get(user=request.user)
        except Labour.DoesNotExist:
            return APIResponse.error(message="Labour profile not found")
        if wr.labour != labour_profile:
            return APIResponse.error(message="Not authorized to decline this request")
        if wr.status != WorkerRequest.Status.PENDING:
            return APIResponse.error(message="Cannot decline a non‑pending request")
        wr.status = WorkerRequest.Status.DECLINED
        wr.save()
        serializer = WorkerRequestSerializer(wr)
        return APIResponse.success(message="Request declined", data=serializer.data)
