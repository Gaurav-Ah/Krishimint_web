import math
from decimal import Decimal

from django.conf import settings
from django.db.models import Q

from labour.models import Labour
from jobs.models import Job


class MatchingService:
    """Calculate weighted matching score between a job and available labourers.

    The service returns a list of dicts with ``labour`` instance, ``score`` (0-100),
    and ``reasons`` providing a human‑readable explanation of the factors that
    contributed to the score.

    Factors considered (weights sum to 100):
    * Distance (30 %) – normalised by the requested radius.
    * Skill match (25 %) – exact match between job ``category`` and labour ``skills``.
    * Availability (15 %) – labour ``available`` flag.
    * Wage compatibility (15 %) – labour ``daily_wage`` ≤ job ``salary``.
    * Rating (15 %) – normalised to a 0‑5 star scale.
    """

    # Weights (percentage of total score)
    WEIGHTS = {
        "distance": 30,
        "skill": 25,
        "availability": 15,
        "wage": 15,
        "rating": 15,
    }

    @staticmethod
    def _distance_km(lat1: float, lng1: float, lat2: float, lng2: float) -> float:
        """Return the great‑circle distance in kilometres using the Haversine formula."""
        r = math.radians
        dlat = r(lat2 - lat1)
        dlng = r(lng2 - lng1)
        a = (
            math.sin(dlat / 2) ** 2
            + math.cos(r(lat1)) * math.cos(r(lat2)) * math.sin(dlng / 2) ** 2
        )
        c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a))
        return 6371.0 * c

    @classmethod
    def _normalize_distance(cls, distance: float, radius: float) -> float:
        """Normalize distance to a 0‑1 range where 0 km = 1 and radius km = 0.
        Distances greater than radius are clamped to 0.
        """
        if radius <= 0:
            return 0.0
        if distance >= radius:
            return 0.0
        return (radius - distance) / radius

    @staticmethod
    def _skill_match(job_category: str, labour_skills: str) -> bool:
        """Simple case‑insensitive substring match.
        ``labour_skills`` is a free‑text field; we consider it a match if the job
        category appears anywhere in the string.
        """
        if not job_category or not labour_skills:
            return False
        return job_category.lower() in labour_skills.lower()

    @staticmethod
    def _wage_compatible(job_salary: Decimal, labour_wage: Decimal) -> bool:
        """Return ``True`` if the labour's daily wage does not exceed the job's salary.
        ``job_salary`` is the maximum daily wage the farmer is willing to pay.
        """
        if job_salary is None or labour_wage is None:
            return False
        return labour_wage <= job_salary

    @staticmethod
    def _normalize_rating(rating: float) -> float:
        """Normalise a 0‑5 rating to a 0‑1 scale.
        Values outside the range are clamped.
        """
        if rating is None:
            return 0.0
        rating = max(0.0, min(5.0, rating))
        return rating / 5.0

    @classmethod
    def match_job(cls, job: Job, radius_km: float = 5.0):
        """Return a list of matching labourers with a transparent score.

        The function queries ``Labour`` objects that are marked ``available`` and
        have a valid location. It then computes an individual score based on the
        weighted factors defined above.
        """
        if not job.latitude or not job.longitude:
            return []
        job_lat = float(job.latitude)
        job_lng = float(job.longitude)

        labour_qs = Labour.objects.filter(
            available=True,
            latitude__isnull=False,
            longitude__isnull=False,
        )

        results = []
        for labour in labour_qs:
            labour_lat = float(labour.latitude)
            labour_lng = float(labour.longitude)
            distance = cls._distance_km(job_lat, job_lng, labour_lat, labour_lng)
            if distance > radius_km:
                continue

            distance_score = cls._normalize_distance(distance, radius_km)
            skill_score = 1.0 if cls._skill_match(job.category, labour.skills) else 0.0
            availability_score = 1.0 if labour.available else 0.0
            wage_score = 1.0 if cls._wage_compatible(job.salary, labour.daily_wage) else 0.0
            rating_score = cls._normalize_rating(labour.rating)

            total_score = (
                distance_score * cls.WEIGHTS["distance"]
                + skill_score * cls.WEIGHTS["skill"]
                + availability_score * cls.WEIGHTS["availability"]
                + wage_score * cls.WEIGHTS["wage"]
                + rating_score * cls.WEIGHTS["rating"]
            )

            reasons = []
            if distance_score > 0:
                reasons.append(f"{distance:.1f} km away")
            if skill_score:
                reasons.append("Skill match")
            if availability_score:
                reasons.append("Available now")
            if wage_score:
                reasons.append("Wage compatible")
            if rating_score > 0:
                reasons.append(f"Rating {labour.rating:.1f}")

            results.append({
                "labour": labour,
                "distance": distance,
                "score": round(total_score, 2),
                "reasons": reasons,
            })

        results.sort(key=lambda x: x["score"], reverse=True)
        return results
