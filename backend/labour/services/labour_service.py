from labour.repositories.labour_repository import LabourRepository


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