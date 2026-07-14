from jobs.models import ApplicationStatus
from jobs.repositories.application_repository import ApplicationRepository


class ApplicationService:

    @staticmethod
    def apply(job, labour):

        if labour.role != "labour":
            raise Exception("Only labour can apply.")

        if ApplicationRepository.already_applied(job, labour):
            raise Exception("Already applied.")

        return ApplicationRepository.create_application(
            job=job,
            labour=labour,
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