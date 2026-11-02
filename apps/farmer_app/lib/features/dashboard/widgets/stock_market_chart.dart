import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/market_price_model.dart';

class StockMarketChart extends StatefulWidget {
  final List<HistoricalPricePoint> historicalPoints;
  final List<ForecastPoint> forecastPoints;
  final String selectedRange;
  final int selectedHorizon;
  final ValueChanged<String> onRangeChanged;
  final ValueChanged<int> onHorizonChanged;
  final bool isForecastMode;
  final ValueChanged<bool> onToggleMode;

  const StockMarketChart({
    super.key,
    required this.historicalPoints,
    required this.forecastPoints,
    required this.selectedRange,
    required this.selectedHorizon,
    required this.onRangeChanged,
    required this.onHorizonChanged,
    required this.isForecastMode,
    required this.onToggleMode,
  });

  @override
  State<StockMarketChart> createState() => _StockMarketChartState();
}

class _StockMarketChartState extends State<StockMarketChart> {
  double? _touchFraction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Mode Switcher & Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _buildTabButton(
                    title: 'Historical',
                    icon: Icons.show_chart_rounded,
                    isActive: !widget.isForecastMode,
                    onTap: () => widget.onToggleMode(false),
                  ),
                  const SizedBox(width: 8),
                  _buildTabButton(
                    title: 'ML Forecast',
                    icon: Icons.auto_graph_rounded,
                    isActive: widget.isForecastMode,
                    onTap: () => widget.onToggleMode(true),
                    badge: '${widget.selectedHorizon}D',
                  ),
                ],
              ),
              // Legend
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Actual',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                  if (widget.isForecastMode) ...[
                    const SizedBox(width: 8),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF8B5CF6),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Forecast',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Time Range / Horizon Selector
          if (!widget.isForecastMode)
            _buildRangeChips()
          else
            _buildHorizonChips(),

          const SizedBox(height: 16),

          // Interactive Chart Canvas
          SizedBox(
            height: 220,
            width: double.infinity,
            child: widget.historicalPoints.isEmpty && widget.forecastPoints.isEmpty
                ? const Center(
                    child: Text(
                      'No price points to display',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  )
                : GestureDetector(
                    onHorizontalDragUpdate: (details) {
                      final box = context.findRenderObject() as RenderBox?;
                      if (box != null) {
                        final local = details.localPosition;
                        setState(() {
                          _touchFraction = (local.dx / box.size.width).clamp(0.0, 1.0);
                        });
                      }
                    },
                    onHorizontalDragEnd: (_) {
                      setState(() {
                        _touchFraction = null;
                      });
                    },
                    onTapDown: (details) {
                      final box = context.findRenderObject() as RenderBox?;
                      if (box != null) {
                        setState(() {
                          _touchFraction = (details.localPosition.dx / box.size.width).clamp(0.0, 1.0);
                        });
                      }
                    },
                    onTapUp: (_) {
                      setState(() {
                        _touchFraction = null;
                      });
                    },
                    child: CustomPaint(
                      painter: _ChartPainter(
                        historicalPoints: widget.historicalPoints,
                        forecastPoints: widget.forecastPoints,
                        isForecastMode: widget.isForecastMode,
                        touchFraction: _touchFraction,
                      ),
                    ),
                  ),
          ),

          const SizedBox(height: 10),

          // Bottom Info Note
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.isForecastMode
                    ? 'Dashed curve indicates predicted trajectory with confidence corridor'
                    : 'Values in ₹/quintal based on official Agmarknet APMC arrivals',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 10,
                ),
              ),
              if (_touchFraction != null)
                Text(
                  'Release to clear',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required String title,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
    String? badge,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isActive ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: AppTextStyles.caption.copyWith(
                color: isActive ? AppColors.primary : AppColors.textSecondary,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              ),
            ),
            if (badge != null && isActive) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRangeChips() {
    final ranges = ['7D', '1M', '3M', '6M', '1Y'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: ranges.map((r) {
          final isSelected = widget.selectedRange == r;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(r),
              selected: isSelected,
              onSelected: (_) => widget.onRangeChanged(r),
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              backgroundColor: AppColors.background,
              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.border,
              ),
              visualDensity: VisualDensity.compact,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHorizonChips() {
    final horizons = [7, 15, 30];
    return Row(
      children: [
        Text(
          'Horizon: ',
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 6),
        ...horizons.map((h) {
          final isSelected = widget.selectedHorizon == h;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text('$h Days'),
              selected: isSelected,
              onSelected: (_) => widget.onHorizonChanged(h),
              selectedColor: const Color(0xFF8B5CF6),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              backgroundColor: AppColors.background,
              side: BorderSide(
                color: isSelected ? const Color(0xFF8B5CF6) : AppColors.border,
              ),
              visualDensity: VisualDensity.compact,
            ),
          );
        }),
      ],
    );
  }
}

class _ChartPainter extends CustomPainter {
  final List<HistoricalPricePoint> historicalPoints;
  final List<ForecastPoint> forecastPoints;
  final bool isForecastMode;
  final double? touchFraction;

  _ChartPainter({
    required this.historicalPoints,
    required this.forecastPoints,
    required this.isForecastMode,
    this.touchFraction,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (historicalPoints.isEmpty && forecastPoints.isEmpty) return;

    // Collect all prices for Y-axis scaling
    List<double> allPrices = [];
    for (var p in historicalPoints) {
      allPrices.add(p.modalPrice);
    }
    if (isForecastMode) {
      for (var f in forecastPoints) {
        allPrices.add(f.predictedPrice);
        allPrices.add(f.lowerBound);
        allPrices.add(f.upperBound);
      }
    }

    if (allPrices.isEmpty) return;

    final double rawMin = allPrices.reduce(math.min);
    final double rawMax = allPrices.reduce(math.max);
    final double padding = (rawMax - rawMin) * 0.15 + 20.0;
    final double minY = math.max(0.0, rawMin - padding);
    final double maxY = rawMax + padding;
    final double priceRange = maxY - minY;

    // Draw horizontal grid lines
    final gridPaint = Paint()
      ..color = AppColors.borderSubtle
      ..strokeWidth = 1.0;

    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    const int gridSteps = 4;
    for (int i = 0; i <= gridSteps; i++) {
      final double y = size.height - (i / gridSteps) * size.height;
      final double priceVal = minY + (i / gridSteps) * priceRange;

      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);

      textPainter.text = TextSpan(
        text: '₹${priceVal.toInt()}',
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 9,
          fontWeight: FontWeight.w500,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(4, y - 12));
    }

    // Partition width: if forecast mode, 55% for history, 45% for forecast
    final double histWidth = isForecastMode && forecastPoints.isNotEmpty ? size.width * 0.55 : size.width;
    final double foreWidth = size.width - histWidth;

    // 1. Draw Historical Price Line and Area Fill
    if (historicalPoints.isNotEmpty) {
      final List<Offset> histOffsets = [];
      final int n = historicalPoints.length;

      for (int i = 0; i < n; i++) {
        final double x = n == 1 ? histWidth / 2 : (i / (n - 1)) * histWidth;
        final double normY = (historicalPoints[i].modalPrice - minY) / priceRange;
        final double y = size.height - (normY * size.height);
        histOffsets.add(Offset(x, y));
      }

      final Path linePath = Path();
      linePath.moveTo(histOffsets.first.dx, histOffsets.first.dy);
      for (int i = 1; i < histOffsets.length; i++) {
        final p0 = histOffsets[i - 1];
        final p1 = histOffsets[i];
        final midX = (p0.dx + p1.dx) / 2;
        linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
      }

      // Area Fill
      final Path fillPath = Path.from(linePath);
      fillPath.lineTo(histOffsets.last.dx, size.height);
      fillPath.lineTo(histOffsets.first.dx, size.height);
      fillPath.close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary.withValues(alpha: 0.25),
            AppColors.primary.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, histWidth, size.height));

      canvas.drawPath(fillPath, fillPaint);

      // Stroke line
      final linePaint = Paint()
        ..color = AppColors.primary
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      canvas.drawPath(linePath, linePaint);
    }

    // 2. Draw Forecast Section (Trajectory & Uncertainty Corridor)
    if (isForecastMode && forecastPoints.isNotEmpty && historicalPoints.isNotEmpty) {
      // Connect from last historical offset
      final double startX = histWidth;
      final double startY = size.height - ((historicalPoints.last.modalPrice - minY) / priceRange * size.height);

      final List<Offset> foreOffsets = [Offset(startX, startY)];
      final List<Offset> lowerOffsets = [Offset(startX, startY)];
      final List<Offset> upperOffsets = [Offset(startX, startY)];

      final int fn = forecastPoints.length;
      for (int i = 0; i < fn; i++) {
        final double x = startX + ((i + 1) / fn) * foreWidth;
        final double yPred = size.height - ((forecastPoints[i].predictedPrice - minY) / priceRange * size.height);
        final double yLow = size.height - ((forecastPoints[i].lowerBound - minY) / priceRange * size.height);
        final double yHigh = size.height - ((forecastPoints[i].upperBound - minY) / priceRange * size.height);

        foreOffsets.add(Offset(x, yPred));
        lowerOffsets.add(Offset(x, yLow));
        upperOffsets.add(Offset(x, yHigh));
      }

      // Draw Uncertainty Band (Corridor between lowerBound and upperBound)
      final Path bandPath = Path();
      bandPath.moveTo(upperOffsets.first.dx, upperOffsets.first.dy);
      for (var pt in upperOffsets) {
        bandPath.lineTo(pt.dx, pt.dy);
      }
      for (int i = lowerOffsets.length - 1; i >= 0; i--) {
        bandPath.lineTo(lowerOffsets[i].dx, lowerOffsets[i].dy);
      }
      bandPath.close();

      final bandPaint = Paint()
        ..color = const Color(0xFF8B5CF6).withValues(alpha: 0.12)
        ..style = PaintingStyle.fill;
      canvas.drawPath(bandPath, bandPaint);

      // Draw Forecast Trajectory Line (Purple)
      final Path foreLinePath = Path();
      foreLinePath.moveTo(foreOffsets.first.dx, foreOffsets.first.dy);
      for (int i = 1; i < foreOffsets.length; i++) {
        final p0 = foreOffsets[i - 1];
        final p1 = foreOffsets[i];
        final midX = (p0.dx + p1.dx) / 2;
        foreLinePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
      }

      final forePaint = Paint()
        ..color = const Color(0xFF8B5CF6)
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke;

      canvas.drawPath(foreLinePath, forePaint);

      // Partition Line
      final partitionPaint = Paint()
        ..color = AppColors.textMuted.withValues(alpha: 0.4)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;

      canvas.drawLine(Offset(startX, 0), Offset(startX, size.height), partitionPaint);

      textPainter.text = const TextSpan(
        text: 'NOW ➔ FORECAST',
        style: TextStyle(
          color: Color(0xFF8B5CF6),
          fontSize: 8,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(startX + 6, 8));
    }

    // 3. Interactive Touch Scrubber Tooltip
    if (touchFraction != null) {
      final double touchX = touchFraction! * size.width;
      final scrubberPaint = Paint()
        ..color = AppColors.textPrimary.withValues(alpha: 0.6)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke;

      canvas.drawLine(Offset(touchX, 0), Offset(touchX, size.height), scrubberPaint);

      // Determine hovered data point
      String tooltipTitle = '';
      String tooltipValue = '';
      Color badgeColor = AppColors.primary;

      if (!isForecastMode || touchX <= histWidth) {
        if (historicalPoints.isNotEmpty) {
          final int idx = ((touchX / histWidth) * (historicalPoints.length - 1)).round().clamp(0, historicalPoints.length - 1);
          final p = historicalPoints[idx];
          tooltipTitle = p.date;
          tooltipValue = '₹${p.modalPrice.toInt()}/qtl';
        }
      } else {
        if (forecastPoints.isNotEmpty) {
          final int idx = (((touchX - histWidth) / foreWidth) * (forecastPoints.length - 1)).round().clamp(0, forecastPoints.length - 1);
          final f = forecastPoints[idx];
          tooltipTitle = f.date;
          tooltipValue = '₹${f.predictedPrice.toInt()} [₹${f.lowerBound.toInt()}-${f.upperBound.toInt()}]';
          badgeColor = const Color(0xFF8B5CF6);
        }
      }

      // Draw Tooltip Box
      if (tooltipTitle.isNotEmpty) {
        textPainter.text = TextSpan(
          children: [
            TextSpan(
              text: '$tooltipTitle\n',
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
            TextSpan(
              text: tooltipValue,
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ],
        );
        textPainter.layout();

        final double boxWidth = textPainter.width + 16;
        final double boxHeight = textPainter.height + 10;
        final double boxX = (touchX - boxWidth / 2).clamp(8.0, size.width - boxWidth - 8.0);
        const double boxY = 24.0;

        final rrect = RRect.fromRectAndRadius(
          Rect.fromLTWH(boxX, boxY, boxWidth, boxHeight),
          const Radius.circular(8),
        );

        final bgPaint = Paint()..color = AppColors.textPrimary.withValues(alpha: 0.9);
        canvas.drawRRect(rrect, bgPaint);

        final borderPaint = Paint()
          ..color = badgeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;
        canvas.drawRRect(rrect, borderPaint);

        textPainter.paint(canvas, Offset(boxX + 8, boxY + 5));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) {
    return true;
  }
}
