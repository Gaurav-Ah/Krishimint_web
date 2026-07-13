from labour.repositories.search_repository import LabourSearchRepository


class LabourSearchService:

    @staticmethod
    def search(request):
        return LabourSearchRepository.search(
            skill=request.GET.get("skill"),
            district=request.GET.get("district"),
            available=request.GET.get("available"),
            min_rating=request.GET.get("min_rating"),
        )