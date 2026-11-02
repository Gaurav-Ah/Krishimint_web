from jobs.repositories.job_repository import JobRepository


class JobService:

    @staticmethod
    def create_job(user, validated_data):
        validated_data["created_by"] = user
        return JobRepository.create_job(**validated_data)

    @staticmethod
    def list_jobs(user):
        # Labour users browse all open jobs posted by any farmer.
        # Farmers see only their own posted jobs.
        if user.role == "labour":
            return JobRepository.get_all_open_jobs()
        return JobRepository.get_jobs_by_user(user)

    @staticmethod
    def get_job(job_id):
        return JobRepository.get_job(job_id)

    @staticmethod
    def update_job(job, validated_data):
        for key, value in validated_data.items():
            setattr(job, key, value)

        return JobRepository.save_job(job)

    @staticmethod
    def delete_job(job):
        JobRepository.delete_job(job)