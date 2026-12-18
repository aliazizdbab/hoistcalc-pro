import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../models/hoist_models.dart';
import '../theme/app_theme.dart';

class DrumCrossSectionCard extends StatelessWidget {
  final HoistCalculationResult result;
  final int activeLayers;
  final ValueChanged<int> onLayersChanged;
  final AppStrings strings;

  const DrumCrossSectionCard({
    super.key,
    required this.result,
    required this.activeLayers,
    required this.onLayersChanged,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final safeLayerCount = activeLayers.clamp(1, result.layers.length);
    final topLayer = result.layers[safeLayerCount - 1];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.layers, color: AppColors.cyan, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.diagramTitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    'D$safeLayerCount: ${topLayer.pitchDiameterInches.toStringAsFixed(2)}"',
                    style: AppTheme.monoReadout.copyWith(
                      fontSize: 12,
                      color: AppColors.cyan,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              height: 210,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: CustomPaint(
                painter: _DrumCrossSectionPainter(
                  bareDiameterInches: result.config.bareDrumDiameterInches,
                  wireDiameterInches: result.config.wireDiameterInches,
                  spoolingPattern: result.config.spoolingPattern,
                  layerCount: safeLayerCount,
                  bareDrumLabel: strings.bareDrumLabel,
                  layerPrefix: strings.layerPrefix,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  strings.diagramLayersShown,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '$safeLayerCount / ${result.layers.length}',
                  style: AppTheme.monoReadout.copyWith(
                    fontSize: 14,
                    color: AppColors.amber,
                  ),
                ),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppColors.cyan,
                inactiveTrackColor: AppColors.surfaceElevated,
                thumbColor: AppColors.amber,
                overlayColor: AppColors.amber.withValues(alpha: 0.2),
                trackHeight: 5,
              ),
              child: Slider(
                value: safeLayerCount.toDouble(),
                min: 1,
                max: result.layers.length.toDouble(),
                divisions: result.layers.length - 1,
                onChanged: (val) => onLayersChanged(val.round()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrumCrossSectionPainter extends CustomPainter {
  final double bareDiameterInches;
  final double wireDiameterInches;
  final SpoolingPattern spoolingPattern;
  final int layerCount;
  final String bareDrumLabel;
  final String layerPrefix;

  const _DrumCrossSectionPainter({
    required this.bareDiameterInches,
    required this.wireDiameterInches,
    required this.spoolingPattern,
    required this.layerCount,
    required this.bareDrumLabel,
    required this.layerPrefix,
  });

  static const List<Color> _layerPalette = [
    Color(0xFF06B6D4), // Layer 1 - Cyan
    Color(0xFF38BDF8), // Layer 2 - Sky
    Color(0xFF10B981), // Layer 3 - Emerald
    Color(0xFFF59E0B), // Layer 4 - Amber
    Color(0xFFFB923C), // Layer 5 - Orange
    Color(0xFFEF4444), // Layer 6 - Red
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.34, size.height * 0.52);
    final maxAllowedRadius = math.min(size.width * 0.28, size.height * 0.42);

    // Compute proportional radii (clamped so thin ropes remain clearly visible)
    final ratio = (bareDiameterInches / math.max(0.25, wireDiameterInches))
        .clamp(8.0, 36.0);
    final stepFactor = spoolingPattern == SpoolingPattern.lebus
        ? math.sqrt(3.0) / 2.0
        : 1.0;

    final totalUnits = (ratio / 2.0) + 1.0 + (layerCount - 1) * stepFactor;
    final unitPx = maxAllowedRadius / totalUnits;
    final bareRadiusPx = (ratio / 2.0) * unitPx;
    final wireRadiusPx = (unitPx * 0.5).clamp(3.0, 12.0);
    final radialStepPx = wireRadiusPx * 2.0 * stepFactor;

    // 1. Subtle radial grid rings
    final gridPaint = Paint()
      ..color = AppColors.border.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // 2. Bare Drum Core (steel cylinder cross-section)
    final drumFill = Paint()
      ..color = const Color(0xFF283545)
      ..style = PaintingStyle.fill;
    final drumStroke = Paint()
      ..color = const Color(0xFF94A3B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawCircle(center, bareRadiusPx, drumFill);
    canvas.drawCircle(center, bareRadiusPx, drumStroke);

    // Center shaft hub
    final hubPaint = Paint()
      ..color = AppColors.background
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, bareRadiusPx * 0.28, hubPaint);
    canvas.drawCircle(center, bareRadiusPx * 0.28, drumStroke);

    // Crosshair on shaft
    canvas.drawLine(
      Offset(center.dx - bareRadiusPx * 0.42, center.dy),
      Offset(center.dx + bareRadiusPx * 0.42, center.dy),
      gridPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - bareRadiusPx * 0.42),
      Offset(center.dx, center.dy + bareRadiusPx * 0.42),
      gridPaint,
    );

    // 3. Draw concentric wire layers
    for (var layer = 1; layer <= layerCount; layer++) {
      final layerColor = _layerPalette[(layer - 1) % _layerPalette.length];
      final pitchRadius = bareRadiusPx + wireRadiusPx + (layer - 1) * radialStepPx;

      // Dashed/thin pitch circle
      final pitchRingPaint = Paint()
        ..color = layerColor.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawCircle(center, pitchRadius, pitchRingPaint);

      // Draw representative wire strands around the circumference
      final strandCount = ((2 * math.pi * pitchRadius) / (wireRadiusPx * 2.15))
          .floor()
          .clamp(12, 64);
      final angleStep = (2 * math.pi) / strandCount;
      final angleOffset = (spoolingPattern == SpoolingPattern.lebus && layer.isEven)
          ? angleStep / 2.0
          : 0.0;

      final wireFill = Paint()
        ..color = layerColor.withValues(alpha: 0.85)
        ..style = PaintingStyle.fill;
      final wireBorder = Paint()
        ..color = AppColors.background
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;

      for (var i = 0; i < strandCount; i++) {
        final theta = i * angleStep + angleOffset;
        final wx = center.dx + pitchRadius * math.cos(theta);
        final wy = center.dy + pitchRadius * math.sin(theta);
        canvas.drawCircle(Offset(wx, wy), wireRadiusPx * 0.88, wireFill);
        canvas.drawCircle(Offset(wx, wy), wireRadiusPx * 0.88, wireBorder);
      }
    }

    // 4. Side cross-section zoomed spooling stack on right half (shows Lebus nesting clearly!)
    final stackAreaLeft = size.width * 0.66;
    final stackAreaRight = size.width * 0.94;
    final stackWidth = stackAreaRight - stackAreaLeft;
    final stackBaseY = size.height * 0.84;

    // Steel drum barrel surface
    final barrelRect = Rect.fromLTWH(stackAreaLeft, stackBaseY, stackWidth, 14);
    canvas.drawRect(barrelRect, drumFill);
    canvas.drawLine(
      Offset(stackAreaLeft, stackBaseY),
      Offset(stackAreaRight, stackBaseY),
      drumStroke,
    );
    // Flanges on left & right of zoomed cross-section
    canvas.drawLine(
      Offset(stackAreaLeft, stackBaseY + 14),
      Offset(stackAreaLeft, size.height * 0.14),
      drumStroke,
    );
    canvas.drawLine(
      Offset(stackAreaRight, stackBaseY + 14),
      Offset(stackAreaRight, size.height * 0.14),
      drumStroke,
    );

    const cols = 5;
    final zoomWireR = (stackWidth / (cols * 2.05)).clamp(5.0, 13.0);
    final zoomStepY = zoomWireR * 2.0 * stepFactor;

    for (var layer = 1; layer <= layerCount; layer++) {
      final layerColor = _layerPalette[(layer - 1) % _layerPalette.length];
      final cy = stackBaseY - zoomWireR - (layer - 1) * zoomStepY;
      if (cy - zoomWireR < size.height * 0.08) break;

      final isOffset = spoolingPattern == SpoolingPattern.lebus && layer.isEven;
      final count = isOffset ? cols - 1 : cols;
      final startX = stackAreaLeft +
          zoomWireR +
          (isOffset ? zoomWireR : 0.0) +
          (stackWidth - cols * zoomWireR * 2.0) / 2.0;

      final fill = Paint()..color = layerColor.withValues(alpha: 0.9);
      final stroke = Paint()
        ..color = AppColors.background
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;

      for (var c = 0; c < count; c++) {
        final cx = startX + c * zoomWireR * 2.0;
        canvas.drawCircle(Offset(cx, cy), zoomWireR * 0.92, fill);
        canvas.drawCircle(Offset(cx, cy), zoomWireR * 0.92, stroke);
      }

      // Layer label tag
      final tp = TextPainter(
        text: TextSpan(
          text: '$layerPrefix$layer',
          style: TextStyle(
            color: layerColor,
            fontSize: 10,
            fontFamily: 'monospace',
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(stackAreaLeft - tp.width - 6, cy - tp.height / 2));
    }

    // Label below bare drum
    final labelPainter = TextPainter(
      text: TextSpan(
        text: '$bareDrumLabel (${bareDiameterInches.toStringAsFixed(1)}")',
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    labelPainter.paint(
      canvas,
      Offset(center.dx - labelPainter.width / 2, size.height - 18),
    );
  }

  @override
  bool shouldRepaint(covariant _DrumCrossSectionPainter oldDelegate) {
    return oldDelegate.bareDiameterInches != bareDiameterInches ||
        oldDelegate.wireDiameterInches != wireDiameterInches ||
        oldDelegate.spoolingPattern != spoolingPattern ||
        oldDelegate.layerCount != layerCount ||
        oldDelegate.bareDrumLabel != bareDrumLabel;
  }
}
