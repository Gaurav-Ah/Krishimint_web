from farmers.models import Farmer


class FarmerRepository:

    @staticmethod
    def create(**validated_data):
        return Farmer.objects.create(**validated_data)

    @staticmethod
    def get_by_user(user):
        return Farmer.objects.filter(user=user).first()

    @staticmethod
    def save(farmer):
        farmer.save()
        return farmer

    @staticmethod
    def delete(farmer):
        farmer.delete()