from labour.repositories.labour_repository import LabourRepository
from labour.models import Labour

class LabourService:

    @staticmethod
    def create(user, validated_data):
        validated_data["user"] = user
        return LabourRepository.create(**validated_data)

    @staticmethod
    def detail(user):
        return LabourRepository.get_by_user(user)

    @staticmethod
    def update(labour, validated_data):

        for key, value in validated_data.items():
            setattr(labour, key, value)

        return LabourRepository.save(labour)

    @staticmethod
    def delete(labour):
        LabourRepository.delete(labour)

    @staticmethod
    def search(request):

        return LabourRepository.search(
            skill=request.GET.get("skill"),
            district=request.GET.get("district"),
            available=request.GET.get("available"),
            min_rating=request.GET.get("min_rating"),
        )
    @staticmethod
    def update_location(user, latitude, longitude, is_online):
        labour, _ = Labour.objects.get_or_create(
            user=user,
            defaults={
                "full_name": user.username or f"Worker {str(user.phone_number)[-4:]}",
                "age": 25,
                "experience": 1,
                "daily_wage": 500.0,
                "skills": "General Labour",
            },
        )

        labour.latitude = latitude
        labour.longitude = longitude
        labour.is_online = is_online

        labour.save(update_fields=[
            "latitude",
            "longitude",
            "is_online",
            "last_seen",
        ])

        return labour