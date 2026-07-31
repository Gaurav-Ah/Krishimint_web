from labour.models import Labour


class LabourProfileRepository:

    @staticmethod
    def create(**validated_data):
        return Labour.objects.create(**validated_data)

    @staticmethod
    def get_by_user(user):
        return Labour.objects.filter(user=user).first()

    @staticmethod
    def save(labour):
        labour.save()
        return labour

    @staticmethod
    def delete(labour):
        labour.delete()