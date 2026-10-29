from rest_framework import serializers
from ..models import MandiPriceRecord


class MandiPriceRecordSerializer(serializers.ModelSerializer):
    price_unit = serializers.SerializerMethodField()
    data_freshness_label = serializers.SerializerMethodField()

    class Meta:
        model = MandiPriceRecord
        fields = [
            "id",
            "commodity",
            "state",
            "district",
            "market",
            "variety",
            "arrival_date",
            "min_price",
            "max_price",
            "modal_price",
            "arrivals_qtl",
            "price_unit",
            "data_source",
            "is_live",
            "data_freshness_label",
            "reported_at",
        ]

    def get_price_unit(self, obj):
        return "₹/quintal"

    def get_data_freshness_label(self, obj):
        if obj.is_live:
            return "Live Market Auction Price"
        return "Latest Available APMC Mandi Bulletin"


class CropSummarySerializer(serializers.Serializer):
    name = serializers.CharField()
    icon = serializers.CharField()
    category = serializers.CharField()
    active_mandis_count = serializers.IntegerField()
    latest_avg_modal_price = serializers.FloatField()
    primary_state = serializers.CharField()


class MandiSummarySerializer(serializers.Serializer):
    market = serializers.CharField()
    district = serializers.CharField()
    state = serializers.CharField()
    latest_arrival_date = serializers.CharField()
    latest_modal_price = serializers.FloatField()
    min_price = serializers.FloatField()
    max_price = serializers.FloatField()
    arrivals_qtl = serializers.FloatField()
    is_live = serializers.BooleanField()


class HistoricalPricePointSerializer(serializers.Serializer):
    date = serializers.CharField()
    modal_price = serializers.FloatField()
    min_price = serializers.FloatField()
    max_price = serializers.FloatField()
    arrivals_qtl = serializers.FloatField()


class MandiComparisonItemSerializer(serializers.Serializer):
    market = serializers.CharField()
    district = serializers.CharField()
    latest_modal_price = serializers.FloatField()
    min_price = serializers.FloatField()
    max_price = serializers.FloatField()
    price_difference_from_target = serializers.FloatField()
    percentage_difference = serializers.FloatField()
    arrivals_qtl = serializers.FloatField()
    latest_date = serializers.CharField()
