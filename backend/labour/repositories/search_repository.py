from labour.models import Labour


class LabourSearchRepository:

    @staticmethod
    def search(
        skill=None,
        district=None,
        available=None,
        min_rating=None,
    ):
        queryset = Labour.objects.all()

        if skill:
            queryset = queryset.filter(skills__icontains=skill)

        if district:
            queryset = queryset.filter(district__icontains=district)

        if available is not None:
            queryset = queryset.filter(available=available)

        if min_rating:
            queryset = queryset.filter(rating__gte=min_rating)

        return queryset