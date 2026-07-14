from jobs.models import JobApplication, ApplicationStatus


class ApplicationRepository:

    @staticmethod
    def create_application(**validated_data):
        return JobApplication.objects.create(**validated_data)

    @staticmethod
    def already_applied(job, labour):
        return JobApplication.objects.filter(
            job=job,
            labour=labour,
        ).exists()

    @staticmethod
    def get_applications(job):
        return JobApplication.objects.filter(job=job)

    @staticmethod
    def get_application(application_id):
        return JobApplication.objects.filter(
            id=application_id,
        ).first()

    @staticmethod
    def save(application):
        application.save()
        return application