from django.urls import path

from .views import AcceptApplicationAPIView, JobAPIView, JobApplicationsAPIView, JobDetailAPIView, ApplyJobAPIView,RejectApplicationAPIView

urlpatterns = [
    path(
        "",
        JobAPIView.as_view(),
        name="jobs",
    ),

    path(
        "<uuid:job_id>/",
        JobDetailAPIView.as_view(),
        name="job-detail",
    ),
    path(
        "<uuid:job_id>/apply/",
        ApplyJobAPIView.as_view(),
        name="apply-job",
    ),
    path(
        "<uuid:job_id>/applications/",
        JobApplicationsAPIView.as_view(),
    ),

    path(
        "applications/<uuid:application_id>/accept/",
        AcceptApplicationAPIView.as_view(),
    ),

    path(
        "applications/<uuid:application_id>/reject/",
        RejectApplicationAPIView.as_view(),
    ),
]
