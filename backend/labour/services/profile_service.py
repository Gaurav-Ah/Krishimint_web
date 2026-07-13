from labour.repositories.profile_repository import LabourProfileRepository


class LabourProfileService:

    @staticmethod
    def create(user, validated_data):
        validated_data["user"] = user
        return LabourProfileRepository.create(**validated_data)

    @staticmethod
    def profile(user):
        return LabourProfileRepository.get_by_user(user)

    @staticmethod
    def update(labour, validated_data):
        for key, value in validated_data.items():
            setattr(labour, key, value)

        return LabourProfileRepository.save(labour)

    @staticmethod
    def delete(labour):
        LabourProfileRepository.delete(labour)