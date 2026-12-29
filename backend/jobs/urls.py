from django.urls import path

from .views import (
    AcceptApplicationAPIView,
    JobAPIView,
    JobApplicationsAPIView,
    JobDetailAPIView,
    ApplyJobAPIView,
    RejectApplicationAPIView,
    MyApplicationsAPIView,
    NearbyWorkersAPIView,
    AllOpenJobsAPIView,
    CreateWorkerRequestAPIView,
    ListFarmerWorkerRequestsAPIView,
    ListLabourWorkerRequestsAPIView,
    AcceptWorkerRequestAPIView,
    DeclineWorkerRequestAPIView,
)


urlpatterns = [
    path(
        "",
        JobAPIView.as_view(),
        name="jobs",
    ),

    # Must be before <uuid:job_id>/ to avoid Django treating
    # "my-applications" as a UUID and returning a 404.
    path(
        "my-applications/",
        MyApplicationsAPIView.as_view(),
        name="my-applications",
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
        "<uuid:job_id>/nearby-workers/",
        NearbyWorkersAPIView.as_view(),
        name="job-nearby-workers",
    ),
    path(
        "<uuid:job_id>/applications/",
        JobApplicationsAPIView.as_view(),
    ),

    path(
        "applications/<uuid:application_id>/accept/",
        AcceptApplicationAPIView.as_view(),
        name="accept-application",
    ),
    path(
        "applications/<uuid:application_id>/reject/",
        RejectApplicationAPIView.as_view(),
        name="reject-application",
    ),

    path(
        "all/",
        AllOpenJobsAPIView.as_view(),
        name="jobs-all",
    ),
    # Worker request endpoints
    path(
        "<uuid:job_id>/request-worker/",
        CreateWorkerRequestAPIView.as_view(),
        name="create-worker-request",
    ),
    path(
        "my-requests/",
        ListFarmerWorkerRequestsAPIView.as_view(),
        name="list-farmer-requests",
    ),
    path(
        "incoming-requests/",
        ListLabourWorkerRequestsAPIView.as_view(),
        name="list-labour-requests",
    ),
    path(
        "requests/<uuid:request_id>/accept/",
        AcceptWorkerRequestAPIView.as_view(),
        name="accept-worker-request",
    ),
    path(
        "requests/<uuid:request_id>/decline/",
        DeclineWorkerRequestAPIView.as_view(),
        name="decline-worker-request",
    ),
]
