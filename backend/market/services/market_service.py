import os
from datetime import datetime, timedelta
from typing import Dict, Any, List, Optional
from django.db.models import Avg, Max, Min, F
from django.core.cache import cache

from ..models import MandiPriceRecord, PriceForecastCache
from ml.inference import CropPriceInferenceEngine

DEFAULT_CROPS_METADATA = [
    {"name": "Onion", "icon": "onion", "category": "Vegetables", "primary_state": "Maharashtra"},
    {"name": "Tomato", "icon": "tomato", "category": "Vegetables", "primary_state": "Maharashtra"},
    {"name": "Soybean", "icon": "soybean", "category": "Oilseeds", "primary_state": "Maharashtra"},
    {"name": "Wheat", "icon": "wheat", "category": "Cereals", "primary_state": "Maharashtra"},
    {"name": "Cotton", "icon": "cotton", "category": "Commercial", "primary_state": "Maharashtra"},
    {"name": "Gram", "icon": "pulses", "category": "Pulses", "primary_state": "Maharashtra"},
    {"name": "Maize", "icon": "corn", "category": "Cereals", "primary_state": "Maharashtra"},
]

RANGE_DAYS_MAP = {
    "7D": 7,
    "15D": 15,
    "1M": 30,
    "3M": 90,
    "6M": 180,
    "1Y": 365,
    "ALL": 3650,
}

class MarketService:
    """Service layer handling mandi prices, market comparisons, and ML forecasts."""

    @classmethod
    def get_available_crops(cls) -> List[Dict[str, Any]]:
        """Returns all supported commodities with active mandi counts and current averages."""
        cache_key = "market_available_crops_summary"
        cached = cache.get(cache_key)
        if cached:
            return cached

        results = []
        for meta in DEFAULT_CROPS_METADATA:
            crop_name = meta["name"]
            qs = MandiPriceRecord.objects.filter(commodity__iexact=crop_name)
            mandi_count = qs.values("market").distinct().count()
            
            latest_date = qs.aggregate(Max("arrival_date"))["arrival_date__max"]
            latest_avg = 0.0
            if latest_date:
                latest_records = qs.filter(arrival_date=latest_date)
                avg_val = latest_records.aggregate(Avg("modal_price"))["modal_price__avg"]
                latest_avg = round(float(avg_val), 2) if avg_val else 0.0

            results.append({
                "name": crop_name,
                "icon": meta["icon"],
                "category": meta["category"],
                "active_mandis_count": max(mandi_count, 1),
                "latest_avg_modal_price": latest_avg,
                "primary_state": meta["primary_state"],
            })

        cache.set(cache_key, results, timeout=300)
        return results

    @classmethod
    def get_available_mandis(cls, crop: str = "Onion", district: Optional[str] = None) -> List[Dict[str, Any]]:
        """Returns mandis reporting prices for the selected crop (deduplicated & cached)."""
        cache_key = f"market_mandis_{crop}_{district or 'all'}".lower()
        cached = cache.get(cache_key)
        if cached:
            return cached

        qs = MandiPriceRecord.objects.filter(commodity__iexact=crop)
        if district:
            qs = qs.filter(district__iexact=district)

        latest_date = qs.aggregate(Max("arrival_date"))["arrival_date__max"]
        if not latest_date:
            return []

        # Fetch recent window records ordered by arrival_date desc in a single query
        records = qs.filter(arrival_date__gte=latest_date - timedelta(days=90)).order_by("-arrival_date")

        seen = {}
        for r in records:
            m_key = r.market.strip().title()
            if m_key not in seen:
                seen[m_key] = {
                    "market": m_key,
                    "district": r.district,
                    "state": r.state,
                    "latest_arrival_date": r.arrival_date.strftime("%Y-%m-%d"),
                    "latest_modal_price": float(r.modal_price),
                    "min_price": float(r.min_price),
                    "max_price": float(r.max_price),
                    "arrivals_qtl": float(r.arrivals_qtl),
                    "is_live": r.is_live,
                }

        output = sorted(list(seen.values()), key=lambda x: x["market"])
        cache.set(cache_key, output, timeout=300)
        return output

    @classmethod
    def get_latest_price(cls, crop: str, mandi: str) -> Optional[Dict[str, Any]]:
        """Retrieves the single latest price record for (crop, mandi)."""
        record = MandiPriceRecord.objects.filter(
            commodity__iexact=crop, market__iexact=mandi
        ).order_by("-arrival_date").first()

        if not record:
            # Fallback to any recent record for this crop
            record = MandiPriceRecord.objects.filter(
                commodity__iexact=crop
            ).order_by("-arrival_date").first()

        if not record:
            return None

        # Calculate 7-day price delta if past records exist
        past_record = MandiPriceRecord.objects.filter(
            commodity__iexact=record.commodity,
            market__iexact=record.market,
            arrival_date__lt=record.arrival_date
        ).order_by("-arrival_date").first()

        change_val = 0.0
        change_pct = 0.0
        if past_record:
            change_val = round(float(record.modal_price) - float(past_record.modal_price), 2)
            if float(past_record.modal_price) > 0:
                change_pct = round((change_val / float(past_record.modal_price)) * 100, 2)

        return {
            "commodity": record.commodity,
            "market": record.market,
            "district": record.district,
            "state": record.state,
            "arrival_date": record.arrival_date.strftime("%Y-%m-%d"),
            "min_price": float(record.min_price),
            "max_price": float(record.max_price),
            "modal_price": float(record.modal_price),
            "arrivals_qtl": float(record.arrivals_qtl),
            "price_unit": "₹/quintal",
            "price_change": change_val,
            "price_change_pct": change_pct,
            "is_live": record.is_live,
            "data_source": record.data_source,
            "data_freshness_label": "Live Market Auction Price" if record.is_live else "Latest Available APMC Mandi Bulletin",
            "reported_at": record.reported_at.isoformat(),
        }

    @classmethod
    def get_historical_prices(cls, crop: str, mandi: str, range_key: str = "1M") -> List[Dict[str, Any]]:
        """Returns time-series price points for the selected range."""
        days = RANGE_DAYS_MAP.get(range_key.upper(), 30)

        latest_record = MandiPriceRecord.objects.filter(
            commodity__iexact=crop, market__iexact=mandi
        ).order_by("-arrival_date").first()

        if not latest_record:
            # Fallback across crop
            latest_record = MandiPriceRecord.objects.filter(
                commodity__iexact=crop
            ).order_by("-arrival_date").first()

        if not latest_record:
            return []

        start_date = latest_record.arrival_date - timedelta(days=days)
        records = MandiPriceRecord.objects.filter(
            commodity__iexact=crop,
            market__iexact=latest_record.market,
            arrival_date__gte=start_date,
            arrival_date__lte=latest_record.arrival_date
        ).order_by("arrival_date")

        output = []
        for r in records:
            output.append({
                "date": r.arrival_date.strftime("%Y-%m-%d"),
                "modal_price": float(r.modal_price),
                "min_price": float(r.min_price),
                "max_price": float(r.max_price),
                "arrivals_qtl": float(r.arrivals_qtl),
            })
        return output

    @classmethod
    def get_mandi_comparison(cls, crop: str, target_mandi: str) -> List[Dict[str, Any]]:
        """Compares target mandi prices against neighbouring supported mandis."""
        cache_key = f"market_compare_{crop}_{target_mandi}".lower()
        cached = cache.get(cache_key)
        if cached:
            return cached

        target_latest = cls.get_latest_price(crop, target_mandi)
        target_price = target_latest["modal_price"] if target_latest else 0.0

        mandis = cls.get_available_mandis(crop=crop)
        comparison = []

        for m in mandis:
            price = m["latest_modal_price"]
            diff = round(price - target_price, 2)
            pct_diff = round((diff / target_price) * 100, 2) if target_price > 0 else 0.0

            comparison.append({
                "market": m["market"],
                "district": m["district"],
                "latest_modal_price": price,
                "min_price": m["min_price"],
                "max_price": m["max_price"],
                "price_difference_from_target": diff,
                "percentage_difference": pct_diff,
                "arrivals_qtl": m["arrivals_qtl"],
                "latest_date": m["latest_arrival_date"],
                "is_target": m["market"].lower() == target_mandi.lower(),
            })

        comparison.sort(key=lambda x: x["latest_modal_price"], reverse=True)
        cache.set(cache_key, comparison, timeout=300)
        return comparison

    @classmethod
    def get_forecast(cls, crop: str, mandi: str, horizon: int = 15) -> Dict[str, Any]:
        """
        Retrieves ML price forecast from cache or generates via CropPriceInferenceEngine.
        """
        horizon = int(horizon)
        if horizon not in [7, 15, 30]:
            horizon = 15

        # Check Cache
        cached_entry = PriceForecastCache.objects.filter(
            commodity__iexact=crop,
            market__iexact=mandi,
            horizon_days=horizon,
        ).first()

        # Re-use cached result if updated in last 6 hours
        if cached_entry and (datetime.now() - cached_entry.updated_at.replace(tzinfo=None)).total_seconds() < 21600:
            return cached_entry.response_payload

        # Run Inference
        result = CropPriceInferenceEngine.get_forecast(crop, mandi, horizon)

        # Store in Cache
        if result.get("forecast_available"):
            PriceForecastCache.objects.update_or_create(
                commodity=crop.title(),
                market=mandi.title(),
                horizon_days=horizon,
                defaults={
                    "latest_observed_price": result["latest_observed_price"],
                    "predicted_price": result["predicted_price"],
                    "trend_direction": result["trend_direction"],
                    "response_payload": result,
                }
            )

        return result
