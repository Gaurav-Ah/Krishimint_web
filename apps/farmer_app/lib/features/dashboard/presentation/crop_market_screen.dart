import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_loading_state.dart';
import '../models/market_price_model.dart';
import '../services/market_service.dart';
import '../widgets/stock_market_chart.dart';
import '../widgets/mandi_comparison_table.dart';

class CropMarketScreen extends StatefulWidget {
  final String initialCrop;
  final String initialMandi;

  const CropMarketScreen({
    super.key,
    this.initialCrop = 'Onion',
    this.initialMandi = 'Nashik',
  });

  @override
  State<CropMarketScreen> createState() => _CropMarketScreenState();
}

class _CropMarketScreenState extends State<CropMarketScreen> {
  final MarketService _marketService = MarketService();

  late String _selectedCrop;
  late String _selectedMandi;
  String _selectedRange = '1M';
  int _selectedHorizon = 15;
  bool _isForecastMode = false;
  bool _isLoading = true;

  List<CropItem> _allCrops = [];
  List<MandiItem> _availableMandis = [];
  LatestPriceModel? _latestPrice;
  List<HistoricalPricePoint> _historicalPoints = [];
  List<MandiComparisonItem> _mandiComparisons = [];
  ForecastModel? _forecast;

  @override
  void initState() {
    super.initState();
    _selectedCrop = widget.initialCrop;
    _selectedMandi = widget.initialMandi;
    _loadMarketData();
  }

  Future<void> _loadMarketData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final cropsFuture = _marketService.getCrops();
      final mandisFuture = _marketService.getMandis(crop: _selectedCrop);

      final crops = await cropsFuture;
      final rawMandis = await mandisFuture;

      // Strictly deduplicate mandis by case-insensitive name
      final seen = <String>{};
      final mandis = rawMandis.where((m) => seen.add(m.market.trim().toLowerCase())).toList();

      // Ensure valid selected mandi exists in list
      if (mandis.isNotEmpty) {
        if (!mandis.any((m) => m.market.toLowerCase() == _selectedMandi.toLowerCase())) {
          _selectedMandi = mandis.first.market;
        } else {
          _selectedMandi = mandis.firstWhere((m) => m.market.toLowerCase() == _selectedMandi.toLowerCase()).market;
        }
      }

      // Fetch all dependent data concurrently for maximum speed
      final results = await Future.wait([
        _marketService.getLatestPrice(crop: _selectedCrop, mandi: _selectedMandi),
        _marketService.getHistoricalPrices(crop: _selectedCrop, mandi: _selectedMandi, range: _selectedRange),
        _marketService.getMandiComparison(crop: _selectedCrop, mandi: _selectedMandi),
        _marketService.getForecast(crop: _selectedCrop, mandi: _selectedMandi, horizon: _selectedHorizon),
      ]);

      if (mounted) {
        setState(() {
          _allCrops = crops;
          _availableMandis = mandis;
          _latestPrice = results[0] as LatestPriceModel?;
          _historicalPoints = results[1] as List<HistoricalPricePoint>;
          _mandiComparisons = results[2] as List<MandiComparisonItem>;
          _forecast = results[3] as ForecastModel?;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading market data: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _onCropSelected(String crop) async {
    if (_selectedCrop == crop) return;
    setState(() {
      _selectedCrop = crop;
      _isLoading = true;
    });
    final mandis = await _marketService.getMandis(crop: crop);
    if (mandis.isNotEmpty) {
      _selectedMandi = mandis.first.market;
    }
    await _loadMarketData();
  }

  Future<void> _onMandiSelected(String mandi) async {
    if (_selectedMandi == mandi) return;
    setState(() {
      _selectedMandi = mandi;
      _isLoading = true;
    });
    await _loadMarketData();
  }

  Future<void> _onRangeChanged(String range) async {
    setState(() {
      _selectedRange = range;
    });
    final history = await _marketService.getHistoricalPrices(
      crop: _selectedCrop,
      mandi: _selectedMandi,
      range: range,
    );
    if (mounted) {
      setState(() {
        _historicalPoints = history;
      });
    }
  }

  Future<void> _onHorizonChanged(int horizon) async {
    setState(() {
      _selectedHorizon = horizon;
    });
    final forecast = await _marketService.getForecast(
      crop: _selectedCrop,
      mandi: _selectedMandi,
      horizon: horizon,
    );
    if (mounted) {
      setState(() {
        _forecast = forecast;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Crop Market Intelligence',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF34D399),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                const Text(
                  'Agmarknet Mandi Network & AI Forecasting',
                  style: TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Market Feed',
            onPressed: _loadMarketData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: AppLoadingState())
          : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _loadMarketData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Crop Selection Horizontal Pills
                    _buildCropSelector(),

                    const SizedBox(height: 16),

                    // Market & District Selector Dropdown
                    _buildMandiSelector(),

                    const SizedBox(height: 16),

                    // Stock-Market Style Live Ticker Card
                    _buildLiveTickerCard(),

                    const SizedBox(height: 16),

                    // Interactive Chart (Historical & ML Forecast)
                    StockMarketChart(
                      historicalPoints: _historicalPoints,
                      forecastPoints: _forecast?.forecastCurve ?? [],
                      selectedRange: _selectedRange,
                      selectedHorizon: _selectedHorizon,
                      onRangeChanged: _onRangeChanged,
                      onHorizonChanged: _onHorizonChanged,
                      isForecastMode: _isForecastMode,
                      onToggleMode: (val) {
                        setState(() {
                          _isForecastMode = val;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    // Forecast Interpretation Card (Trend, Uncertainty bounds, Model accuracy)
                    if (_forecast != null && _forecast!.forecastAvailable)
                      _buildForecastInterpretationCard()
                    else if (_forecast != null && !_forecast!.forecastAvailable)
                      _buildInsufficientDataNotice(),

                    const SizedBox(height: 16),

                    // Inter-Mandi Comparison Table
                    MandiComparisonTable(
                      comparisons: _mandiComparisons,
                      targetMandi: _selectedMandi,
                      onSelectMandi: _onMandiSelected,
                    ),

                    const SizedBox(height: 16),

                    // Mandatory Market Realization & Advisory Disclaimer
                    _buildAdvisoryDisclaimerCard(),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildCropSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _allCrops.map((crop) {
          final isSelected = crop.name.toLowerCase() == _selectedCrop.toLowerCase();
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => _onCropSelected(crop.name),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    Icon(
                      _getCropIcon(crop.name),
                      size: 18,
                      color: isSelected ? Colors.white : AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      crop.name,
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMandiSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'APMC Mandi & District',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                _availableMandis.isEmpty
                    ? Text(
                        _selectedMandi,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      )
                    : DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _availableMandis.any((m) => m.market == _selectedMandi)
                              ? _selectedMandi
                              : _availableMandis.first.market,
                          isDense: true,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary),
                          items: _availableMandis.map((m) {
                            return DropdownMenuItem<String>(
                              value: m.market,
                              child: Text(
                                '${m.market} (${m.district}, ${m.state})',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              _onMandiSelected(val);
                            }
                          },
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveTickerCard() {
    final price = _latestPrice?.modalPrice ?? 0.0;
    final minP = _latestPrice?.minPrice ?? 0.0;
    final maxP = _latestPrice?.maxPrice ?? 0.0;
    final change = _latestPrice?.priceChange ?? 0.0;
    final changePct = _latestPrice?.priceChangePct ?? 0.0;
    final arrivalDate = _latestPrice?.arrivalDate ?? 'Recent';
    final arrivals = _latestPrice?.arrivalsQtl ?? 0.0;
    final freshness = _latestPrice?.dataFreshnessLabel ?? 'Verified APMC Mandi Report';
    final isPositive = change >= 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Commodity & Freshness Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    '$_selectedCrop Market Rate',
                    style: AppTextStyles.heading3.copyWith(fontSize: 16),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _selectedMandi,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      freshness,
                      style: const TextStyle(
                        color: Color(0xFF047857),
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Price & Delta
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '₹${price.toInt()}',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                '₹/quintal',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isPositive
                      ? AppColors.success.withValues(alpha: 0.12)
                      : AppColors.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      isPositive ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                      size: 13,
                      color: isPositive ? AppColors.success : AppColors.error,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '${isPositive ? '+' : ''}₹${change.abs().toInt()} (${changePct.abs().toStringAsFixed(1)}%)',
                      style: TextStyle(
                        color: isPositive ? AppColors.success : AppColors.error,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.borderSubtle),
          const SizedBox(height: 12),

          // Sub-details: Min-Max Auction Range & Arrivals Volume
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildDetailItem('Auction Range', '₹${minP.toInt()} - ₹${maxP.toInt()}'),
              _buildDetailItem('Daily Arrivals', '${arrivals.toInt()} Quintals'),
              _buildDetailItem('Observed Date', arrivalDate),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textMuted,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildForecastInterpretationCard() {
    final fc = _forecast!;
    final trend = fc.trendDirection;
    final isRising = trend.toLowerCase() == 'rising';
    final isFalling = trend.toLowerCase() == 'falling';

    final Color trendColor = isRising
        ? const Color(0xFF10B981)
        : (isFalling ? const Color(0xFFEF4444) : const Color(0xFFF59E0B));

    final IconData trendIcon = isRising
        ? Icons.trending_up_rounded
        : (isFalling ? Icons.trending_down_rounded : Icons.trending_flat_rounded);

    final meta = fc.metadata;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B5CF6).withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with AI Tag
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B5CF6).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.psychology_rounded,
                      color: Color(0xFF8B5CF6),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${fc.horizonDays}-Day Price Forecast',
                        style: AppTextStyles.heading3.copyWith(fontSize: 15),
                      ),
                      Text(
                        'Powered by XGBoost Multi-Horizon Pipeline',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: trendColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: trendColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(trendIcon, size: 14, color: trendColor),
                    const SizedBox(width: 4),
                    Text(
                      trend.toUpperCase(),
                      style: TextStyle(
                        color: trendColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Predicted Target & Expected Price Range
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6).withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.15)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Predicted Modal Price',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Text(
                          '₹${fc.predictedPrice.toInt()}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF6D28D9),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${fc.priceChange >= 0 ? '+' : ''}${fc.priceChangePct.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: trendColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Expected Range (80% CI)',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '₹${fc.expectedMin.toInt()} - ₹${fc.expectedMax.toInt()}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Model Verification Disclosures (Holdout MAE / RMSE vs Baseline)
          if (meta != null) ...[
            Text(
              'HOLD OUT MODEL EVALUATION METRICS',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textMuted,
                fontSize: 9,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: _buildMetricTile(
                    'Holdout MAE',
                    '₹${meta.holdoutMae.toStringAsFixed(1)}/qtl',
                    'Vs ₹${meta.baselineMae.toStringAsFixed(1)} Naive',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricTile(
                    'Holdout RMSE',
                    '₹${meta.holdoutRmse.toStringAsFixed(1)}/qtl',
                    'Vs ₹${meta.baselineRmse.toStringAsFixed(1)} Naive',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricTile(
                    'Improvement',
                    '${meta.improvementMaePct >= 0 ? '+' : ''}${meta.improvementMaePct.toStringAsFixed(1)}%',
                    'Over Persistence',
                    highlightColor: meta.improvementMaePct >= 0 ? AppColors.success : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricTile(String label, String value, String subtext, {Color? highlightColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: highlightColor ?? AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            subtext,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 8,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildInsufficientDataNotice() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: Color(0xFFD97706), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Forecast Notice',
                  style: TextStyle(
                    color: Color(0xFF92400E),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _forecast?.reason ?? 'Verified historical mandi arrival data is insufficient for this crop and market pair. Showing observed mandi rates.',
                  style: const TextStyle(
                    color: Color(0xFFB45309),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdvisoryDisclaimerCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.shield_outlined, color: AppColors.textSecondary, size: 16),
              const SizedBox(width: 6),
              Text(
                'Farmer Selling Advisory & Market Disclosures',
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '1. Mandi forecasts do not represent guaranteed farm-gate selling prices. Actual returns vary due to local transport costs (approx. ₹50-₹150/qtl), moisture grade deductions, mandi cess, and auction bidding intensity.\n'
            '2. Peak forecasted dates should not be taken as guaranteed selling days. Monitor localized weather, warehouse holding capacity, and nearby mandi spreads before dispatching produce.',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontSize: 10,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCropIcon(String name) {
    switch (name.toLowerCase()) {
      case 'onion':
        return Icons.circle_outlined;
      case 'tomato':
        return Icons.brightness_1_rounded;
      case 'soybean':
        return Icons.eco_rounded;
      case 'wheat':
        return Icons.grass_rounded;
      case 'cotton':
        return Icons.cloud_outlined;
      case 'gram':
      case 'maize':
        return Icons.grain_rounded;
      default:
        return Icons.agriculture_rounded;
    }
  }
}
