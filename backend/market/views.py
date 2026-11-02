from rest_framework.views import APIView
from rest_framework.permissions import AllowAny
from rest_framework import status

from core.responses.api_response import APIResponse
from .services.market_service import MarketService


class CropsListView(APIView):
    """Lists all available crops supported for market intelligence."""
    permission_classes = [AllowAny]

    def get(self, request):
        crops = MarketService.get_available_crops()
        return APIResponse.success(
            data={"crops": crops},
            message="Supported crops retrieved successfully",
        )


class MandisListView(APIView):
    """Lists APMC mandis reporting prices for a given crop and district."""
    permission_classes = [AllowAny]

    def get(self, request):
        crop = request.query_params.get("crop", "Onion")
        district = request.query_params.get("district")
        mandis = MarketService.get_available_mandis(crop=crop, district=district)
        return APIResponse.success(
            data={"mandis": mandis, "selected_crop": crop},
            message="Available mandis retrieved successfully",
        )


class LatestPriceView(APIView):
    """Retrieves the latest available mandi price report for a crop and mandi."""
    permission_classes = [AllowAny]

    def get(self, request):
        crop = request.query_params.get("crop", "Onion")
        mandi = request.query_params.get("mandi", "Pune")
        latest = MarketService.get_latest_price(crop=crop, mandi=mandi)

        if not latest:
            return APIResponse.error(
                message=f"No market price records found for {crop} in {mandi}.",
                status_code=status.HTTP_404_NOT_FOUND,
            )

        return APIResponse.success(
            data=latest,
            message="Latest mandi price retrieved successfully",
        )


class HistoricalPricesView(APIView):
    """Retrieves historical mandi price chart points across selectable horizons (7D, 1M, 3M, 6M, 1Y)."""
    permission_classes = [AllowAny]

    def get(self, request):
        crop = request.query_params.get("crop", "Onion")
        mandi = request.query_params.get("mandi", "Pune")
        range_key = request.query_params.get("range", "1M")

        history = MarketService.get_historical_prices(crop=crop, mandi=mandi, range_key=range_key)
        return APIResponse.success(
            data={
                "commodity": crop,
                "market": mandi,
                "range": range_key,
                "total_points": len(history),
                "points": history,
            },
            message="Historical price series retrieved successfully",
        )


class MandiCompareView(APIView):
    """Compares prices across major APMC mandis for a given crop."""
    permission_classes = [AllowAny]

    def get(self, request):
        crop = request.query_params.get("crop", "Onion")
        mandi = request.query_params.get("mandi", "Pune")

        comparison = MarketService.get_mandi_comparison(crop=crop, target_mandi=mandi)
        return APIResponse.success(
            data={
                "target_crop": crop,
                "target_mandi": mandi,
                "comparisons": comparison,
            },
            message="Mandi comparison retrieved successfully",
        )


class ForecastView(APIView):
    """Returns ML-generated crop price forecast with expected ranges and metric disclosures."""
    permission_classes = [AllowAny]

    def get(self, request):
        crop = request.query_params.get("crop", "Onion")
        mandi = request.query_params.get("mandi", "Pune")
        horizon = request.query_params.get("horizon", "15")

        try:
            horizon_int = int(horizon)
        except ValueError:
            horizon_int = 15

        forecast_data = MarketService.get_forecast(crop=crop, mandi=mandi, horizon=horizon_int)
        return APIResponse.success(
            data=forecast_data,
            message="Crop price forecast retrieved successfully",
        )
