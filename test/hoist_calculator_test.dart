import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import 'package:hoistcalc_pro/engine/hoist_calculator.dart';
import 'package:hoistcalc_pro/models/hoist_models.dart';

void main() {
  group('HoistCalculator - Exact Engineering Formulas', () {
    test('Verifies benchmark: 8 ft bare drum, 1.5 in wire, 10 lines, Lebus', () {
      final bareDiamIn = HoistCalculator.diameterInchesFromCircumference(
        8.0,
        CircumferenceUnit.ft,
      );

      final config = HoistConfig(
        bareDrumDiameterInches: bareDiamIn,
        wireDiameterInches: 1.5,
        linesStrung: 10,
        spoolingPattern: SpoolingPattern.lebus,
        wrapsPerLayer: 24,
        deadWraps: 10,
        targetTravelFeet: 93.0,
      );

      final result = HoistCalculator.calculate(config, layerCount: 6);

      // Verify benchmark traveling block rise per wrap for Layers 1..4
      expect(result.layers[0].blockRiseFeetPerWrap, closeTo(0.839, 0.001));
      expect(result.layers[1].blockRiseFeetPerWrap, closeTo(0.907, 0.001));
      expect(result.layers[2].blockRiseFeetPerWrap, closeTo(0.975, 0.001));
      expect(result.layers[3].blockRiseFeetPerWrap, closeTo(1.043, 0.001));

      // Verify D/d ratio = (96 / pi) / 1.5 = 20.3718 -> Safe (Green, >= 20)
      expect(result.drumToRopeRatio, closeTo(20.372, 0.005));
      expect(result.ratioStatus, DrumRatioStatus.safe);

      // Verify Mechanical Advantage & Speed Ratio
      expect(result.idealMechanicalAdvantage, 10);
      expect(result.speedRatio, 10);

      // Verify Layer 1 percentage increase is 0 and upper layers are positive
      expect(result.layers[0].percentIncreaseOverLayer1, 0.0);
      expect(result.layers[1].percentIncreaseOverLayer1, greaterThan(8.0));
    });

    test('Verifies Smooth (Non-Nested) spooling increases pitch diameter by 2*d per layer', () {
      const config = HoistConfig(
        bareDrumDiameterInches: 30.0,
        wireDiameterInches: 1.25,
        linesStrung: 12,
        spoolingPattern: SpoolingPattern.smooth,
      );

      final result = HoistCalculator.calculate(config, layerCount: 4);

      expect(result.layers[0].pitchDiameterInches, closeTo(31.25, 1e-9));
      expect(result.layers[1].pitchDiameterInches, closeTo(33.75, 1e-9));
      expect(result.layers[2].pitchDiameterInches, closeTo(36.25, 1e-9));
      expect(result.layers[3].pitchDiameterInches, closeTo(38.75, 1e-9));
    });

    test('Verifies Drum-to-Rope Ratio (D/d) status thresholds', () {
      expect(HoistCalculator.evaluateRatioStatus(20.0), DrumRatioStatus.safe);
      expect(HoistCalculator.evaluateRatioStatus(24.5), DrumRatioStatus.safe);
      expect(HoistCalculator.evaluateRatioStatus(19.99), DrumRatioStatus.warning);
      expect(HoistCalculator.evaluateRatioStatus(16.0), DrumRatioStatus.warning);
      expect(HoistCalculator.evaluateRatioStatus(15.99), DrumRatioStatus.critical);
      expect(HoistCalculator.evaluateRatioStatus(12.0), DrumRatioStatus.critical);
    });

    test('Auto-syncs Circumference (ft/m) and Diameter (in/mm) accurately', () {
      final dInFromFt = HoistCalculator.diameterInchesFromCircumference(
        8.0,
        CircumferenceUnit.ft,
      );
      expect(dInFromFt, closeTo(96.0 / math.pi, 1e-9));

      final circFtBack = HoistCalculator.circumferenceFromDiameterInches(
        dInFromFt,
        CircumferenceUnit.ft,
      );
      expect(circFtBack, closeTo(8.0, 1e-9));

      final circM = HoistCalculator.circumferenceFromDiameterInches(
        dInFromFt,
        CircumferenceUnit.m,
      );
      expect(circM, closeTo(8.0 * 0.3048, 1e-9));

      final dInFromM = HoistCalculator.diameterInchesFromCircumference(
        circM,
        CircumferenceUnit.m,
      );
      expect(dInFromM, closeTo(dInFromFt, 1e-9));
    });

    test('Stand Travel Simulator accurately spools across multiple layers', () {
      final config = HoistConfig.defaultSample().copyWith(
        wrapsPerLayer: 20,
        deadWraps: 10,
        targetTravelFeet: 93.0,
      );

      final result = HoistCalculator.calculate(config);
      final sim = result.standTravel;

      // Starts on Layer 1 (10 dead wraps -> 10 wraps remaining on Layer 1)
      expect(sim.startingLayer, 1);
      // 10 wraps on Layer 1 gives ~8.393 ft
      // 20 wraps on Layer 2 gives ~18.146 ft (cum ~26.538 ft)
      // 20 wraps on Layer 3 gives ~19.506 ft (cum ~46.045 ft)
      // 20 wraps on Layer 4 gives ~20.866 ft (cum ~66.911 ft)
      // 20 wraps on Layer 5 gives ~22.227 ft (cum ~89.138 ft)
      // Remaining ~3.862 ft on Layer 6
      expect(sim.endingLayer, 6);
      expect(sim.segments.length, 6);
      expect(sim.totalFastLineFeet, closeTo(93.0 * 10.0, 1e-6));

      final sumRise = sim.segments.fold<double>(0.0, (s, seg) => s + seg.blockRiseFeet);
      expect(sumRise, closeTo(93.0, 1e-6));
    });
  });
}
