from labour.models import Labour
from django.db.models import Q

class LabourRepository:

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
    
    @staticmethod
    def search(
        skill=None,
        district=None,
        available=None,
        min_rating=None,
    ):

        queryset = Labour.objects.all()

        if skill:
            queryset = queryset.filter(
                skills__icontains=skill,
            )

        if district:
            queryset = queryset.filter(
                district__icontains=district,
            )

        if available is not None:
            queryset = queryset.filter(
                available=available,
            )

        if min_rating:
            queryset = queryset.filter(
                rating__gte=min_rating,
            )

        return queryset