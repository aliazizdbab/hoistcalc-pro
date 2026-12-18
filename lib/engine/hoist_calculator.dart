import 'dart:math' as math;
import '../models/hoist_models.dart';

/// High-precision physics & geometry calculation engine for oilfield drawworks.
class HoistCalculator {
  static const double inchesPerFoot = 12.0;
  static const double mmPerInch = 25.4;
  static const double cmPerInch = 2.54;
  static const double metersPerFoot = 0.3048;
  static final double lebusFactor = math.sqrt(3.0); // ~1.7320508075688772
  static const double smoothFactor = 2.0;

  // --- Unit Conversions ---

  static double feetToInches(double ft) => ft * inchesPerFoot;
  static double inchesToFeet(double inches) => inches / inchesPerFoot;
  static double metersToInches(double m) => (m / metersPerFoot) * inchesPerFoot;
  static double inchesToMeters(double inches) =>
      (inches / inchesPerFoot) * metersPerFoot;
  static double mmToInches(double mm) => mm / mmPerInch;
  static double inchesToMm(double inches) => inches * mmPerInch;
  static double feetToMeters(double ft) => ft * metersPerFoot;
  static double metersToFeet(double m) => m / metersPerFoot;

  /// Auto-sync Bare Drum Diameter (in) from Bare Drum Circumference (ft or m).
  static double diameterInchesFromCircumference(
    double circumference,
    CircumferenceUnit unit,
  ) {
    final circInches = unit == CircumferenceUnit.ft
        ? feetToInches(circumference)
        : metersToInches(circumference);
    return circInches / math.pi;
  }

  /// Auto-sync Bare Drum Circumference (ft or m) from Bare Drum Diameter (in).
  static double circumferenceFromDiameterInches(
    double diameterInches,
    CircumferenceUnit unit,
  ) {
    final circInches = diameterInches * math.pi;
    return unit == CircumferenceUnit.ft
        ? inchesToFeet(circInches)
        : inchesToMeters(circInches);
  }

  /// Layer pitch factor: sqrt(3) for Lebus/Helical Nested, 2.0 for Smooth/Non-Nested.
  static double layerPitchMultiplier(SpoolingPattern pattern) {
    return pattern == SpoolingPattern.lebus ? lebusFactor : smoothFactor;
  }

  /// Calculate pitch diameter (in) for a given 1-based layer number.
  /// Layer 1: D_1 = D_bare + d
  /// Layer n: D_n = D_bare + d + (n - 1) * k * d
  static double pitchDiameterInches({
    required double bareDrumDiameterInches,
    required double wireDiameterInches,
    required int layerNumber,
    required SpoolingPattern pattern,
  }) {
    assert(layerNumber >= 1);
    final k = layerPitchMultiplier(pattern);
    return bareDrumDiameterInches +
        wireDiameterInches +
        (layerNumber - 1) * k * wireDiameterInches;
  }

  /// Evaluate Drum-to-Rope Ratio status (API RP 9B engineering guidance).
  static DrumRatioStatus evaluateRatioStatus(double ratio) {
    if (ratio >= 20.0) return DrumRatioStatus.safe;
    if (ratio >= 16.0) return DrumRatioStatus.warning;
    return DrumRatioStatus.critical;
  }

  /// Compute a single layer's exact metrics including full-layer travel capacity.
  static LayerCalculation calculateLayer({
    required HoistConfig config,
    required int layerNumber,
    double? layer1BlockRiseFeet,
  }) {
    final dPitchIn = pitchDiameterInches(
      bareDrumDiameterInches: config.bareDrumDiameterInches,
      wireDiameterInches: config.wireDiameterInches,
      layerNumber: layerNumber,
      pattern: config.spoolingPattern,
    );

    final fastLineInches = math.pi * dPitchIn;
    final fastLineFeet = fastLineInches / inchesPerFoot;
    final fastLineMeters = fastLineFeet * metersPerFoot;

    final safeLines = math.max(1, config.linesStrung);
    final blockRiseFeet = fastLineFeet / safeLines;
    final blockRiseInches = blockRiseFeet * inchesPerFoot;
    final blockRiseCm = blockRiseInches * cmPerInch;

    final wrapsCap = config.wrapsCapacityForLayer(layerNumber);
    final fullLayerRiseFeet = wrapsCap * blockRiseFeet;
    final fullLayerRiseMeters = feetToMeters(fullLayerRiseFeet);

    final baseRise = layer1BlockRiseFeet ?? blockRiseFeet;
    final pctIncrease = baseRise > 0
        ? ((blockRiseFeet - baseRise) / baseRise) * 100.0
        : 0.0;

    return LayerCalculation(
      layerNumber: layerNumber,
      wrapsCapacity: wrapsCap,
      pitchDiameterInches: dPitchIn,
      pitchDiameterMm: dPitchIn * mmPerInch,
      fastLineFeetPerWrap: fastLineFeet,
      fastLineMetersPerWrap: fastLineMeters,
      blockRiseFeetPerWrap: blockRiseFeet,
      blockRiseInchesPerWrap: blockRiseInches,
      blockRiseCmPerWrap: blockRiseCm,
      fullLayerRiseFeet: fullLayerRiseFeet,
      fullLayerRiseMeters: fullLayerRiseMeters,
      percentIncreaseOverLayer1: layerNumber == 1 ? 0.0 : pctIncrease,
    );
  }

  /// Resolves the exact (startingLayer, usedWrapsOnStartLayer) given total initial wraps on drum.
  static (int, int) _resolveStartPosition(HoistConfig config) {
    var remainingInitialWraps = math.max(0, config.deadWraps);
    var layer = 1;
    const maxLayers = 50;

    while (layer < maxLayers) {
      final cap = config.wrapsCapacityForLayer(layer);
      if (remainingInitialWraps < cap) {
        return (layer, remainingInitialWraps);
      }
      remainingInitialWraps -= cap;
      layer++;
    }
    return (layer, 0);
  }

  /// Mode A: Simulate wrap-by-wrap spooling for a TARGET TRAVELING BLOCK HEIGHT.
  static StandTravelResult simulateStandTravel(HoistConfig config) {
    final targetFeet = math.max(0.0, config.targetTravelFeet);
    final (startingLayer, initialUsedOnStartLayer) =
        _resolveStartPosition(config);

    if (targetFeet <= 0 ||
        config.bareDrumDiameterInches <= 0 ||
        config.wireDiameterInches <= 0 ||
        config.linesStrung <= 0) {
      return StandTravelResult(
        totalRevolutions: 0,
        startingLayer: startingLayer,
        startingWrapOnLayer: initialUsedOnStartLayer.toDouble(),
        endingLayer: startingLayer,
        endingWrapOnLayer: initialUsedOnStartLayer.toDouble(),
        totalFastLineFeet: 0,
        totalFastLineMeters: 0,
        achievedTravelFeet: 0,
        achievedTravelMeters: 0,
        achievedTravelCm: 0,
        segments: const [],
      );
    }

    var remainingFeet = targetFeet;
    var currentLayer = startingLayer;
    var totalRevs = 0.0;
    var totalFastLineFt = 0.0;
    var totalRiseFt = 0.0;
    final segments = <LayerTravelSegment>[];

    const maxLayers = 50;
    var iterations = 0;

    while (remainingFeet > 1e-9 && iterations < maxLayers) {
      final layerCalc = calculateLayer(
        config: config,
        layerNumber: currentLayer,
      );
      final layerCap = layerCalc.wrapsCapacity;
      final startWrap =
          currentLayer == startingLayer ? initialUsedOnStartLayer : 0;
      final availableWraps = layerCap - startWrap;

      if (availableWraps <= 0) {
        currentLayer++;
        iterations++;
        continue;
      }

      final maxLayerRiseFeet = availableWraps * layerCalc.blockRiseFeetPerWrap;

      if (remainingFeet <= maxLayerRiseFeet + 1e-9) {
        final wrapsNeeded = remainingFeet / layerCalc.blockRiseFeetPerWrap;
        final fastLineUsed = wrapsNeeded * layerCalc.fastLineFeetPerWrap;
        totalRevs += wrapsNeeded;
        totalFastLineFt += fastLineUsed;
        totalRiseFt += remainingFeet;
        segments.add(
          LayerTravelSegment(
            layerNumber: currentLayer,
            layerCapacity: layerCap,
            startWrapOnLayer: startWrap.toDouble(),
            endWrapOnLayer: startWrap + wrapsNeeded,
            wrapsUsed: wrapsNeeded,
            blockRiseFeet: remainingFeet,
            blockRiseMeters: feetToMeters(remainingFeet),
            fastLineFeet: fastLineUsed,
            fastLineMeters: feetToMeters(fastLineUsed),
          ),
        );
        remainingFeet = 0;
        break;
      } else {
        final fastLineUsed = availableWraps * layerCalc.fastLineFeetPerWrap;
        totalRevs += availableWraps;
        totalFastLineFt += fastLineUsed;
        totalRiseFt += maxLayerRiseFeet;
        remainingFeet -= maxLayerRiseFeet;
        segments.add(
          LayerTravelSegment(
            layerNumber: currentLayer,
            layerCapacity: layerCap,
            startWrapOnLayer: startWrap.toDouble(),
            endWrapOnLayer: layerCap.toDouble(),
            wrapsUsed: availableWraps.toDouble(),
            blockRiseFeet: maxLayerRiseFeet,
            blockRiseMeters: feetToMeters(maxLayerRiseFeet),
            fastLineFeet: fastLineUsed,
            fastLineMeters: feetToMeters(fastLineUsed),
          ),
        );
        currentLayer++;
        iterations++;
      }
    }

    final endingLayer =
        segments.isEmpty ? startingLayer : segments.last.layerNumber;
    final endingWrap = segments.isEmpty
        ? initialUsedOnStartLayer.toDouble()
        : segments.last.endWrapOnLayer;

    return StandTravelResult(
      totalRevolutions: totalRevs,
      startingLayer: startingLayer,
      startingWrapOnLayer: initialUsedOnStartLayer.toDouble(),
      endingLayer: endingLayer,
      endingWrapOnLayer: endingWrap,
      totalFastLineFeet: totalFastLineFt,
      totalFastLineMeters: feetToMeters(totalFastLineFt),
      achievedTravelFeet: totalRiseFt,
      achievedTravelMeters: feetToMeters(totalRiseFt),
      achievedTravelCm: totalRiseFt * inchesPerFoot * cmPerInch,
      segments: segments,
    );
  }

  /// Mode B: Simulate wrap-by-wrap spooling for a TARGET NUMBER OF DRUM REVOLUTIONS.
  static StandTravelResult simulateByRevolutions(HoistConfig config) {
    final targetRevs = math.max(0.0, config.targetRevolutions);
    final (startingLayer, initialUsedOnStartLayer) =
        _resolveStartPosition(config);

    if (targetRevs <= 0 ||
        config.bareDrumDiameterInches <= 0 ||
        config.wireDiameterInches <= 0 ||
        config.linesStrung <= 0) {
      return StandTravelResult(
        totalRevolutions: 0,
        startingLayer: startingLayer,
        startingWrapOnLayer: initialUsedOnStartLayer.toDouble(),
        endingLayer: startingLayer,
        endingWrapOnLayer: initialUsedOnStartLayer.toDouble(),
        totalFastLineFeet: 0,
        totalFastLineMeters: 0,
        achievedTravelFeet: 0,
        achievedTravelMeters: 0,
        achievedTravelCm: 0,
        segments: const [],
      );
    }

    var remainingRevs = targetRevs;
    var currentLayer = startingLayer;
    var totalFastLineFt = 0.0;
    var totalRiseFt = 0.0;
    final segments = <LayerTravelSegment>[];

    const maxLayers = 50;
    var iterations = 0;

    while (remainingRevs > 1e-9 && iterations < maxLayers) {
      final layerCalc = calculateLayer(
        config: config,
        layerNumber: currentLayer,
      );
      final layerCap = layerCalc.wrapsCapacity;
      final startWrap =
          currentLayer == startingLayer ? initialUsedOnStartLayer : 0;
      final availableWraps = (layerCap - startWrap).toDouble();

      if (availableWraps <= 0) {
        currentLayer++;
        iterations++;
        continue;
      }

      final usedOnLayer = math.min(remainingRevs, availableWraps);
      final riseFt = usedOnLayer * layerCalc.blockRiseFeetPerWrap;
      final fastLineFt = usedOnLayer * layerCalc.fastLineFeetPerWrap;

      totalRiseFt += riseFt;
      totalFastLineFt += fastLineFt;
      remainingRevs -= usedOnLayer;

      segments.add(
        LayerTravelSegment(
          layerNumber: currentLayer,
          layerCapacity: layerCap,
          startWrapOnLayer: startWrap.toDouble(),
          endWrapOnLayer: startWrap + usedOnLayer,
          wrapsUsed: usedOnLayer,
          blockRiseFeet: riseFt,
          blockRiseMeters: feetToMeters(riseFt),
          fastLineFeet: fastLineFt,
          fastLineMeters: feetToMeters(fastLineFt),
        ),
      );

      if (remainingRevs > 1e-9) {
        currentLayer++;
        iterations++;
      }
    }

    final endingLayer =
        segments.isEmpty ? startingLayer : segments.last.layerNumber;
    final endingWrap = segments.isEmpty
        ? initialUsedOnStartLayer.toDouble()
        : segments.last.endWrapOnLayer;

    return StandTravelResult(
      totalRevolutions: targetRevs - remainingRevs,
      startingLayer: startingLayer,
      startingWrapOnLayer: initialUsedOnStartLayer.toDouble(),
      endingLayer: endingLayer,
      endingWrapOnLayer: endingWrap,
      totalFastLineFeet: totalFastLineFt,
      totalFastLineMeters: feetToMeters(totalFastLineFt),
      achievedTravelFeet: totalRiseFt,
      achievedTravelMeters: feetToMeters(totalRiseFt),
      achievedTravelCm: totalRiseFt * inchesPerFoot * cmPerInch,
      segments: segments,
    );
  }

  /// Full calculation pass for Layers 1..layerCount (default 6) + D/d ratio + both Simulators.
  static HoistCalculationResult calculate(
    HoistConfig config, {
    int layerCount = 6,
  }) {
    final safeBareDiam = math.max(0.0001, config.bareDrumDiameterInches);
    final safeWireDiam = math.max(0.0001, config.wireDiameterInches);
    final safeLines = math.max(1, config.linesStrung);
    final safeWraps = math.max(1, config.wrapsPerLayer);
    final safeDead = math.max(0, config.deadWraps);

    final sanitized = config.copyWith(
      bareDrumDiameterInches: safeBareDiam,
      wireDiameterInches: safeWireDiam,
      linesStrung: safeLines,
      wrapsPerLayer: safeWraps,
      deadWraps: safeDead,
    );

    final layer1 = calculateLayer(config: sanitized, layerNumber: 1);
    final layers = <LayerCalculation>[layer1];

    for (var i = 2; i <= layerCount; i++) {
      layers.add(
        calculateLayer(
          config: sanitized,
          layerNumber: i,
          layer1BlockRiseFeet: layer1.blockRiseFeetPerWrap,
        ),
      );
    }

    final ratio = safeBareDiam / safeWireDiam;
    final ratioStatus = evaluateRatioStatus(ratio);
    final standTravel = simulateStandTravel(sanitized);
    final revolutionTravel = simulateByRevolutions(sanitized);

    return HoistCalculationResult(
      config: sanitized,
      layers: layers,
      drumToRopeRatio: ratio,
      ratioStatus: ratioStatus,
      idealMechanicalAdvantage: safeLines,
      speedRatio: safeLines,
      standTravel: standTravel,
      revolutionTravel: revolutionTravel,
    );
  }
}
