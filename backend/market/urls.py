from django.urls import path
from .views import (
    CropsListView,
    MandisListView,
    LatestPriceView,
    HistoricalPricesView,
    MandiCompareView,
    ForecastView,
)

urlpatterns = [
    path("crops/", CropsListView.as_view(), name="market-crops"),
    path("mandis/", MandisListView.as_view(), name="market-mandis"),
    path("prices/latest/", LatestPriceView.as_view(), name="market-latest-price"),
    path("prices/history/", HistoricalPricesView.as_view(), name="market-price-history"),
    path("compare/", MandiCompareView.as_view(), name="market-compare"),
    path("forecast/", ForecastView.as_view(), name="market-forecast"),
]
