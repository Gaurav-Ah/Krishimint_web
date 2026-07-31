#from httpcore import request
from rest_framework.permissions import IsAuthenticated
from rest_framework.views import APIView

from core.responses.api_response import APIResponse
from jobs.serializers.job_serializer import JobSerializer
from jobs.services.job_service import JobService
from jobs.permissions import IsJobOwner

from jobs.services.application_service import ApplicationService
from jobs.serializers.application_serializer import JobApplicationSerializer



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
        self.check_object_permissions(request, job)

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
            return APIResponse.error(message="Job not found")

        applications = ApplicationService.get_applications(job)

        serializer = JobApplicationSerializer(
            applications,
            many=True,
        )

        return APIResponse.success(
            message="Applications fetched successfully",
            data=serializer.data,
        )


class AcceptApplicationAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request, application_id):

        application = ApplicationService.get_application(application_id)

        if application is None:
            return APIResponse.error(message="Application not found")

        application = ApplicationService.accept(application)

        return APIResponse.success(
            message="Application accepted",
            data=JobApplicationSerializer(application).data,
        )


class RejectApplicationAPIView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request, application_id):

        application = ApplicationService.get_application(application_id)

        if application is None:
            return APIResponse.error(message="Application not found")

        application = ApplicationService.reject(application)

        return APIResponse.success(
            message="Application rejected",
            data=JobApplicationSerializer(application).data,
        )