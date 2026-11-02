class CropItem {
  final String name;
  final String icon;
  final String category;
  final int activeMandisCount;
  final double latestAvgModalPrice;
  final String primaryState;

  CropItem({
    required this.name,
    required this.icon,
    required this.category,
    required this.activeMandisCount,
    required this.latestAvgModalPrice,
    required this.primaryState,
  });

  factory CropItem.fromJson(Map<String, dynamic> json) {
    return CropItem(
      name: json['name']?.toString() ?? '',
      icon: json['icon']?.toString() ?? 'crop',
      category: json['category']?.toString() ?? 'General',
      activeMandisCount: json['active_mandis_count'] is num ? (json['active_mandis_count'] as num).toInt() : 1,
      latestAvgModalPrice: json['latest_avg_modal_price'] is num ? (json['latest_avg_modal_price'] as num).toDouble() : 0.0,
      primaryState: json['primary_state']?.toString() ?? 'Maharashtra',
    );
  }
}

class MandiItem {
  final String market;
  final String district;
  final String state;
  final String latestArrivalDate;
  final double latestModalPrice;
  final double minPrice;
  final double maxPrice;
  final double arrivalsQtl;
  final bool isLive;

  MandiItem({
    required this.market,
    required this.district,
    required this.state,
    required this.latestArrivalDate,
    required this.latestModalPrice,
    required this.minPrice,
    required this.maxPrice,
    required this.arrivalsQtl,
    required this.isLive,
  });

  factory MandiItem.fromJson(Map<String, dynamic> json) {
    return MandiItem(
      market: json['market']?.toString() ?? '',
      district: json['district']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      latestArrivalDate: json['latest_arrival_date']?.toString() ?? '',
      latestModalPrice: json['latest_modal_price'] is num ? (json['latest_modal_price'] as num).toDouble() : 0.0,
      minPrice: json['min_price'] is num ? (json['min_price'] as num).toDouble() : 0.0,
      maxPrice: json['max_price'] is num ? (json['max_price'] as num).toDouble() : 0.0,
      arrivalsQtl: json['arrivals_qtl'] is num ? (json['arrivals_qtl'] as num).toDouble() : 0.0,
      isLive: json['is_live'] == true,
    );
  }
}

class LatestPriceModel {
  final String commodity;
  final String market;
  final String district;
  final String state;
  final String arrivalDate;
  final double minPrice;
  final double maxPrice;
  final double modalPrice;
  final double arrivalsQtl;
  final String priceUnit;
  final double priceChange;
  final double priceChangePct;
  final bool isLive;
  final String dataSource;
  final String dataFreshnessLabel;
  final String reportedAt;

  LatestPriceModel({
    required this.commodity,
    required this.market,
    required this.district,
    required this.state,
    required this.arrivalDate,
    required this.minPrice,
    required this.maxPrice,
    required this.modalPrice,
    required this.arrivalsQtl,
    required this.priceUnit,
    required this.priceChange,
    required this.priceChangePct,
    required this.isLive,
    required this.dataSource,
    required this.dataFreshnessLabel,
    required this.reportedAt,
  });

  factory LatestPriceModel.fromJson(Map<String, dynamic> json) {
    return LatestPriceModel(
      commodity: json['commodity']?.toString() ?? '',
      market: json['market']?.toString() ?? '',
      district: json['district']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      arrivalDate: json['arrival_date']?.toString() ?? '',
      minPrice: json['min_price'] is num ? (json['min_price'] as num).toDouble() : 0.0,
      maxPrice: json['max_price'] is num ? (json['max_price'] as num).toDouble() : 0.0,
      modalPrice: json['modal_price'] is num ? (json['modal_price'] as num).toDouble() : 0.0,
      arrivalsQtl: json['arrivals_qtl'] is num ? (json['arrivals_qtl'] as num).toDouble() : 0.0,
      priceUnit: json['price_unit']?.toString() ?? '₹/quintal',
      priceChange: json['price_change'] is num ? (json['price_change'] as num).toDouble() : 0.0,
      priceChangePct: json['price_change_pct'] is num ? (json['price_change_pct'] as num).toDouble() : 0.0,
      isLive: json['is_live'] == true,
      dataSource: json['data_source']?.toString() ?? 'AGMARKNET',
      dataFreshnessLabel: json['data_freshness_label']?.toString() ?? 'Latest Available Mandi Report',
      reportedAt: json['reported_at']?.toString() ?? '',
    );
  }
}

class HistoricalPricePoint {
  final String date;
  final double modalPrice;
  final double minPrice;
  final double maxPrice;
  final double arrivalsQtl;

  HistoricalPricePoint({
    required this.date,
    required this.modalPrice,
    required this.minPrice,
    required this.maxPrice,
    required this.arrivalsQtl,
  });

  factory HistoricalPricePoint.fromJson(Map<String, dynamic> json) {
    return HistoricalPricePoint(
      date: json['date']?.toString() ?? '',
      modalPrice: json['modal_price'] is num ? (json['modal_price'] as num).toDouble() : 0.0,
      minPrice: json['min_price'] is num ? (json['min_price'] as num).toDouble() : 0.0,
      maxPrice: json['max_price'] is num ? (json['max_price'] as num).toDouble() : 0.0,
      arrivalsQtl: json['arrivals_qtl'] is num ? (json['arrivals_qtl'] as num).toDouble() : 0.0,
    );
  }
}

class MandiComparisonItem {
  final String market;
  final String district;
  final double latestModalPrice;
  final double minPrice;
  final double maxPrice;
  final double priceDifferenceFromTarget;
  final double percentageDifference;
  final double arrivalsQtl;
  final String latestDate;
  final bool isTarget;

  MandiComparisonItem({
    required this.market,
    required this.district,
    required this.latestModalPrice,
    required this.minPrice,
    required this.maxPrice,
    required this.priceDifferenceFromTarget,
    required this.percentageDifference,
    required this.arrivalsQtl,
    required this.latestDate,
    required this.isTarget,
  });

  factory MandiComparisonItem.fromJson(Map<String, dynamic> json) {
    return MandiComparisonItem(
      market: json['market']?.toString() ?? '',
      district: json['district']?.toString() ?? '',
      latestModalPrice: json['latest_modal_price'] is num ? (json['latest_modal_price'] as num).toDouble() : 0.0,
      minPrice: json['min_price'] is num ? (json['min_price'] as num).toDouble() : 0.0,
      maxPrice: json['max_price'] is num ? (json['max_price'] as num).toDouble() : 0.0,
      priceDifferenceFromTarget: json['price_difference_from_target'] is num ? (json['price_difference_from_target'] as num).toDouble() : 0.0,
      percentageDifference: json['percentage_difference'] is num ? (json['percentage_difference'] as num).toDouble() : 0.0,
      arrivalsQtl: json['arrivals_qtl'] is num ? (json['arrivals_qtl'] as num).toDouble() : 0.0,
      latestDate: json['latest_date']?.toString() ?? '',
      isTarget: json['is_target'] == true,
    );
  }
}

class ForecastPoint {
  final String date;
  final int dayOffset;
  final double predictedPrice;
  final double lowerBound;
  final double upperBound;

  ForecastPoint({
    required this.date,
    required this.dayOffset,
    required this.predictedPrice,
    required this.lowerBound,
    required this.upperBound,
  });

  factory ForecastPoint.fromJson(Map<String, dynamic> json) {
    return ForecastPoint(
      date: json['date']?.toString() ?? '',
      dayOffset: json['day_offset'] is num ? (json['day_offset'] as num).toInt() : 1,
      predictedPrice: json['predicted_price'] is num ? (json['predicted_price'] as num).toDouble() : 0.0,
      lowerBound: json['lower_bound'] is num ? (json['lower_bound'] as num).toDouble() : 0.0,
      upperBound: json['upper_bound'] is num ? (json['upper_bound'] as num).toDouble() : 0.0,
    );
  }
}

class ModelMetadata {
  final String modelName;
  final double holdoutMae;
  final double holdoutRmse;
  final double holdoutMape;
  final double baselineMae;
  final double baselineRmse;
  final double improvementMaePct;
  final double improvementRmsePct;

  ModelMetadata({
    required this.modelName,
    required this.holdoutMae,
    required this.holdoutRmse,
    required this.holdoutMape,
    required this.baselineMae,
    required this.baselineRmse,
    required this.improvementMaePct,
    required this.improvementRmsePct,
  });

  factory ModelMetadata.fromJson(Map<String, dynamic> json) {
    final imp = json['improvement_pct'] as Map<String, dynamic>? ?? {};
    return ModelMetadata(
      modelName: json['model_name']?.toString() ?? 'XGBoost Time-Series Regressor',
      holdoutMae: json['holdout_mae'] is num ? (json['holdout_mae'] as num).toDouble() : 0.0,
      holdoutRmse: json['holdout_rmse'] is num ? (json['holdout_rmse'] as num).toDouble() : 0.0,
      holdoutMape: json['holdout_mape'] is num ? (json['holdout_mape'] as num).toDouble() : 0.0,
      baselineMae: json['baseline_mae'] is num ? (json['baseline_mae'] as num).toDouble() : 0.0,
      baselineRmse: json['baseline_rmse'] is num ? (json['baseline_rmse'] as num).toDouble() : 0.0,
      improvementMaePct: imp['mae'] is num ? (imp['mae'] as num).toDouble() : 0.0,
      improvementRmsePct: imp['rmse'] is num ? (imp['rmse'] as num).toDouble() : 0.0,
    );
  }
}

class ForecastModel {
  final bool forecastAvailable;
  final String? reason;
  final String commodity;
  final String market;
  final int horizonDays;
  final String unit;
  final double latestObservedPrice;
  final String latestObservationDate;
  final double predictedPrice;
  final double priceChange;
  final double priceChangePct;
  final String trendDirection; // Rising, Falling, Stable
  final double expectedMin;
  final double expectedMax;
  final String forecastGeneratedAt;
  final String dataSource;
  final String latestReportDate;
  final ModelMetadata? metadata;
  final String disclaimer;
  final List<ForecastPoint> forecastCurve;

  ForecastModel({
    required this.forecastAvailable,
    this.reason,
    required this.commodity,
    required this.market,
    required this.horizonDays,
    required this.unit,
    required this.latestObservedPrice,
    required this.latestObservationDate,
    required this.predictedPrice,
    required this.priceChange,
    required this.priceChangePct,
    required this.trendDirection,
    required this.expectedMin,
    required this.expectedMax,
    required this.forecastGeneratedAt,
    required this.dataSource,
    required this.latestReportDate,
    this.metadata,
    required this.disclaimer,
    required this.forecastCurve,
  });

  factory ForecastModel.fromJson(Map<String, dynamic> json) {
    final available = json['forecast_available'] == true;
    final range = json['expected_price_range'] as Map<String, dynamic>? ?? {};
    final freshness = json['data_freshness'] as Map<String, dynamic>? ?? {};
    final metaJson = json['model_metadata'] as Map<String, dynamic>?;
    final rawCurve = json['forecast_curve'] as List? ?? [];

    return ForecastModel(
      forecastAvailable: available,
      reason: json['reason']?.toString(),
      commodity: json['commodity']?.toString() ?? '',
      market: json['market']?.toString() ?? '',
      horizonDays: json['horizon_days'] is num ? (json['horizon_days'] as num).toInt() : 15,
      unit: json['unit']?.toString() ?? '₹/quintal',
      latestObservedPrice: json['latest_observed_price'] is num ? (json['latest_observed_price'] as num).toDouble() : 0.0,
      latestObservationDate: json['latest_observation_date']?.toString() ?? '',
      predictedPrice: json['predicted_price'] is num ? (json['predicted_price'] as num).toDouble() : 0.0,
      priceChange: json['price_change'] is num ? (json['price_change'] as num).toDouble() : 0.0,
      priceChangePct: json['price_change_pct'] is num ? (json['price_change_pct'] as num).toDouble() : 0.0,
      trendDirection: json['trend_direction']?.toString() ?? 'Stable',
      expectedMin: range['min'] is num ? (range['min'] as num).toDouble() : 0.0,
      expectedMax: range['max'] is num ? (range['max'] as num).toDouble() : 0.0,
      forecastGeneratedAt: json['forecast_generated_at']?.toString() ?? '',
      dataSource: freshness['source']?.toString() ?? 'Agmarknet APMC Government of India',
      latestReportDate: freshness['latest_report_date']?.toString() ?? '',
      metadata: metaJson != null ? ModelMetadata.fromJson(metaJson) : null,
      disclaimer: json['disclaimer']?.toString() ?? '',
      forecastCurve: rawCurve.map((e) => ForecastPoint.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}
