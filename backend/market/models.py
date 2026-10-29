from django.db import models


class MandiPriceRecord(models.Model):
    """
    Stores historical and latest mandi arrival and price bulletins.
    All prices are strictly normalized to INR per quintal (₹/quintal).
    """
    commodity = models.CharField(max_length=100, db_index=True)
    state = models.CharField(max_length=100, default="Maharashtra", db_index=True)
    district = models.CharField(max_length=100, db_index=True)
    market = models.CharField(max_length=100, db_index=True)
    variety = models.CharField(max_length=100, default="Local / Hybrid")

    arrival_date = models.DateField(db_index=True)
    min_price = models.DecimalField(max_digits=10, decimal_places=2, help_text="Minimum price in ₹/quintal")
    max_price = models.DecimalField(max_digits=10, decimal_places=2, help_text="Maximum price in ₹/quintal")
    modal_price = models.DecimalField(max_digits=10, decimal_places=2, help_text="Modal auction price in ₹/quintal")
    arrivals_qtl = models.DecimalField(max_digits=12, decimal_places=2, default=0.0, help_text="Total arrivals in quintals")

    data_source = models.CharField(max_length=100, default="AGMARKNET (Govt. of India)")
    is_live = models.BooleanField(default=False, help_text="True if real-time intraday price, False if reported mandi bulletin")
    reported_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "market_mandi_prices"
        ordering = ["-arrival_date", "market"]
        constraints = [
            models.UniqueConstraint(
                fields=["commodity", "market", "arrival_date"],
                name="unique_mandi_commodity_daily_record"
            )
        ]
        indexes = [
            models.Index(fields=["commodity", "market", "arrival_date"]),
            models.Index(fields=["commodity", "arrival_date"]),
        ]

    def __str__(self):
        return f"{self.commodity} @ {self.market} ({self.arrival_date}): ₹{self.modal_price}/qtl"


class PriceForecastCache(models.Model):
    """
    Caches model-generated forecasts and confidence bands to minimize inference overhead.
    """
    commodity = models.CharField(max_length=100, db_index=True)
    market = models.CharField(max_length=100, db_index=True)
    horizon_days = models.IntegerField(default=15)
    latest_observed_price = models.DecimalField(max_digits=10, decimal_places=2)
    predicted_price = models.DecimalField(max_digits=10, decimal_places=2)
    trend_direction = models.CharField(max_length=20, default="Stable")
    response_payload = models.JSONField(help_text="Complete structured forecast payload")
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "market_forecast_cache"
        unique_together = ("commodity", "market", "horizon_days")

    def __str__(self):
        return f"Forecast: {self.commodity} @ {self.market} ({self.horizon_days}d): ₹{self.predicted_price}/qtl"
