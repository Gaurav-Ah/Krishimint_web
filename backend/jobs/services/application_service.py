from jobs.models import ApplicationStatus
from jobs.repositories.application_repository import ApplicationRepository


class ApplicationService:

    @staticmethod
    def apply(job, labour_or_user):
        from labour.models import Labour
        from django.contrib.auth import get_user_model
        User = get_user_model()

        if isinstance(labour_or_user, Labour):
            user = labour_or_user.user
        elif isinstance(labour_or_user, User):
            user = labour_or_user
        else:
            user = getattr(labour_or_user, "user", labour_or_user)

        if ApplicationRepository.already_applied(job, user):
            raise Exception("Already applied.")

        return ApplicationRepository.create_application(
            job=job,
            labour=user,
        )

    @staticmethod
    def get_applications(job):
        return ApplicationRepository.get_applications(job)

    @staticmethod
    def accept(application):

        application.status = ApplicationStatus.ACCEPTED

        return ApplicationRepository.save(application)

    @staticmethod
    def reject(application):

        application.status = ApplicationStatus.REJECTED

        return ApplicationRepository.save(application)

    @staticmethod
    def get_application(application_id):
        return ApplicationRepository.get_application(application_id)

    @staticmethod
    def get_my_applications(user):
        return ApplicationRepository.get_applications_by_labour(user)