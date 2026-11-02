from datetime import date, timedelta
from django.test import TestCase
from rest_framework.test import APIClient
from rest_framework import status

from market.models import MandiPriceRecord, PriceForecastCache
from market.services.market_service import MarketService


class MarketPriceIntelligenceTests(TestCase):
    def setUp(self):
        self.client = APIClient()

        # Seed test mandi records
        today = date(2026, 10, 20)
        for i in range(15):
            d = today - timedelta(days=14 - i)
            MandiPriceRecord.objects.create(
                commodity="Onion",
                state="Maharashtra",
                district="Nashik",
                market="Nashik",
                arrival_date=d,
                min_price=1000.0 + (i * 20),
                max_price=1500.0 + (i * 20),
                modal_price=1200.0 + (i * 20),
                arrivals_qtl=500.0,
                data_source="AGMARKNET Test",
                is_live=False,
            )

        # Seed neighbouring market for comparison
        MandiPriceRecord.objects.create(
            commodity="Onion",
            state="Maharashtra",
            district="Pune",
            market="Pune",
            arrival_date=today,
            min_price=1350.0,
            max_price=1750.0,
            modal_price=1550.0,
            arrivals_qtl=800.0,
            data_source="AGMARKNET Test",
            is_live=False,
        )

    def test_get_available_crops(self):
        response = self.client.get("/api/v1/market/crops/")
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertTrue(response.data["success"])
        crops = response.data["data"]["crops"]
        self.assertTrue(len(crops) > 0)
        onion = next((c for c in crops if c["name"] == "Onion"), None)
        self.assertIsNotNone(onion)
        self.assertEqual(onion["primary_state"], "Maharashtra")

    def test_get_mandis_for_crop(self):
        response = self.client.get("/api/v1/market/mandis/?crop=Onion")
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertTrue(response.data["success"])
        mandis = response.data["data"]["mandis"]
        market_names = [m["market"] for m in mandis]
        self.assertIn("Nashik", market_names)
        self.assertIn("Pune", market_names)

    def test_latest_price_retrieval(self):
        response = self.client.get("/api/v1/market/prices/latest/?crop=Onion&mandi=Nashik")
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertTrue(response.data["success"])
        data = response.data["data"]
        self.assertEqual(data["commodity"], "Onion")
        self.assertEqual(data["market"], "Nashik")
        self.assertEqual(data["modal_price"], 1480.0)
        self.assertEqual(data["price_unit"], "₹/quintal")

    def test_historical_prices(self):
        response = self.client.get("/api/v1/market/prices/history/?crop=Onion&mandi=Nashik&range=7D")
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertTrue(response.data["success"])
        points = response.data["data"]["points"]
        self.assertTrue(len(points) >= 7)

    def test_mandi_comparison(self):
        response = self.client.get("/api/v1/market/compare/?crop=Onion&mandi=Nashik")
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertTrue(response.data["success"])
        comparisons = response.data["data"]["comparisons"]
        self.assertTrue(len(comparisons) >= 2)

    def test_forecast_endpoint(self):
        response = self.client.get("/api/v1/market/forecast/?crop=Onion&mandi=Nashik&horizon=15")
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertTrue(response.data["success"])
        data = response.data["data"]
        self.assertTrue(data["forecast_available"])
        self.assertIn("predicted_price", data)
        self.assertIn("trend_direction", data)
        self.assertIn("model_metadata", data)
        self.assertIn("forecast_curve", data)
        self.assertEqual(len(data["forecast_curve"]), 15)

    def test_invalid_crop_graceful_handling(self):
        response = self.client.get("/api/v1/market/prices/latest/?crop=NonExistentCrop123&mandi=Unknown")
        self.assertEqual(response.status_code, status.HTTP_404_NOT_FOUND)
        self.assertFalse(response.data["success"])
