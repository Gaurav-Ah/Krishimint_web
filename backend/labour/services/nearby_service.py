from core.utils.location import calculate_distance
from labour.models import Labour


class NearbyLabourService:

    @staticmethod
    def nearby(lat, lng, radius=10):

        result = []

        labourers = Labour.objects.filter(
            available=True,
            is_online=True,
        )

        for labour in labourers:

            if labour.latitude is None or labour.longitude is None:
                continue

            distance = calculate_distance(
                lat,
                lng,
                labour.latitude,
                labour.longitude,
            )

            if distance <= radius:

                result.append(
                    {
                        "labour": labour,
                        "distance": round(distance, 2),
                    }
                )

        result.sort(
            key=lambda x: x["distance"]
        )

        return result