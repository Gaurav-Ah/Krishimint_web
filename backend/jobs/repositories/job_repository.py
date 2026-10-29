from jobs.models import Job


class JobRepository:

    @staticmethod
    def create_job(**validated_data):
        return Job.objects.create(**validated_data)

    @staticmethod
    def get_all_jobs():
        return Job.objects.select_related("created_by").all()

    @staticmethod
    def get_job(job_id):
        return Job.objects.filter(id=job_id).first()

    @staticmethod
    def save_job(job):
        job.save()
        return job

    @staticmethod
    def delete_job(job):
        job.delete()

    @staticmethod
    def get_jobs_by_user(user):
        return Job.objects.select_related("created_by").filter(created_by=user)

    @staticmethod
    def get_all_open_jobs():
        return Job.objects.select_related("created_by").filter(status="OPEN")