import 'package:flutter/foundation.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_constants.dart';
import '../models/market_price_model.dart';

class MarketService {
  final ApiClient _apiClient = ApiClient();

  /// Fetches all crops supported by the market intelligence platform
  Future<List<CropItem>> getCrops() async {
    try {
      final response = await _apiClient.get(ApiConstants.marketCrops);
      if (response.data['success'] == true) {
        final List raw = response.data['data']['crops'] as List? ?? [];
        return raw.map((e) => CropItem.fromJson(e as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      debugPrint('MarketService.getCrops error: $e');
    }
    return [
      CropItem(name: 'Onion', icon: 'onion', category: 'Vegetables', activeMandisCount: 36, latestAvgModalPrice: 1200, primaryState: 'Maharashtra'),
      CropItem(name: 'Tomato', icon: 'tomato', category: 'Vegetables', activeMandisCount: 22, latestAvgModalPrice: 1850, primaryState: 'Maharashtra'),
      CropItem(name: 'Soybean', icon: 'soybean', category: 'Oilseeds', activeMandisCount: 28, latestAvgModalPrice: 4250, primaryState: 'Maharashtra'),
      CropItem(name: 'Wheat', icon: 'wheat', category: 'Cereals', activeMandisCount: 30, latestAvgModalPrice: 2350, primaryState: 'Maharashtra'),
      CropItem(name: 'Cotton', icon: 'cotton', category: 'Commercial', activeMandisCount: 18, latestAvgModalPrice: 7100, primaryState: 'Maharashtra'),
    ];
  }

  /// Fetches APMC mandis reporting for a specific crop and district
  Future<List<MandiItem>> getMandis({required String crop, String? district}) async {
    try {
      final Map<String, dynamic> params = {'crop': crop};
      if (district != null && district.isNotEmpty) {
        params['district'] = district;
      }
      final response = await _apiClient.get(
        ApiConstants.marketMandis,
        queryParameters: params,
      );
      if (response.data['success'] == true) {
        final List raw = response.data['data']['mandis'] as List? ?? [];
        return raw.map((e) => MandiItem.fromJson(e as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      debugPrint('MarketService.getMandis error: $e');
    }
    return [];
  }

  /// Fetches the latest available mandi price
  Future<LatestPriceModel?> getLatestPrice({required String crop, required String mandi}) async {
    try {
      final response = await _apiClient.get(
        ApiConstants.marketLatestPrice,
        queryParameters: {'crop': crop, 'mandi': mandi},
      );
      if (response.data['success'] == true) {
        return LatestPriceModel.fromJson(response.data['data'] as Map<String, dynamic>);
      }
    } catch (e) {
      debugPrint('MarketService.getLatestPrice error: $e');
    }
    return null;
  }

  /// Fetches historical price series (7D, 1M, 3M, 6M, 1Y)
  Future<List<HistoricalPricePoint>> getHistoricalPrices({
    required String crop,
    required String mandi,
    String range = '1M',
  }) async {
    try {
      final response = await _apiClient.get(
        ApiConstants.marketHistoricalPrices,
        queryParameters: {
          'crop': crop,
          'mandi': mandi,
          'range': range,
        },
      );
      if (response.data['success'] == true) {
        final List raw = response.data['data']['points'] as List? ?? [];
        return raw.map((e) => HistoricalPricePoint.fromJson(e as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      debugPrint('MarketService.getHistoricalPrices error: $e');
    }
    return [];
  }

  /// Fetches price comparison between target mandi and neighbouring mandis
  Future<List<MandiComparisonItem>> getMandiComparison({
    required String crop,
    required String mandi,
  }) async {
    try {
      final response = await _apiClient.get(
        ApiConstants.marketCompare,
        queryParameters: {'crop': crop, 'mandi': mandi},
      );
      if (response.data['success'] == true) {
        final List raw = response.data['data']['comparisons'] as List? ?? [];
        return raw.map((e) => MandiComparisonItem.fromJson(e as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      debugPrint('MarketService.getMandiComparison error: $e');
    }
    return [];
  }

  /// Retrieves ML price forecast from XGBoost multi-horizon pipeline
  Future<ForecastModel?> getForecast({
    required String crop,
    required String mandi,
    int horizon = 15,
  }) async {
    try {
      final response = await _apiClient.get(
        ApiConstants.marketForecast,
        queryParameters: {
          'crop': crop,
          'mandi': mandi,
          'horizon': horizon.toString(),
        },
      );
      if (response.data['success'] == true) {
        return ForecastModel.fromJson(response.data['data'] as Map<String, dynamic>);
      }
    } catch (e) {
      debugPrint('MarketService.getForecast error: $e');
    }
    return null;
  }
}
