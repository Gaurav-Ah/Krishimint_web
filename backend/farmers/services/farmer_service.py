from farmers.repositories.farmer_repository import FarmerRepository


class FarmerService:

    @staticmethod
    def create(user, validated_data):
        validated_data["user"] = user
        return FarmerRepository.create(**validated_data)

    @staticmethod
    def profile(user):
        return FarmerRepository.get_by_user(user)

    @staticmethod
    def update(farmer, validated_data):

        for key, value in validated_data.items():
            setattr(farmer, key, value)

        return FarmerRepository.save(farmer)

    @staticmethod
    def delete(farmer):
        FarmerRepository.delete(farmer)