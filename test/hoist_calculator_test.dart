import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import 'package:hoistcalc_pro/engine/hoist_calculator.dart';
import 'package:hoistcalc_pro/models/hoist_models.dart';
import 'package:hoistcalc_pro/services/update_checker.dart';
import 'package:hoistcalc_pro/utils/number_parser.dart';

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

    test('Verifies 38 wraps on Layer 1 with both Uniform and Lebus Alternating modes', () {
      final base = HoistConfig.defaultSample().copyWith(
        wrapsPerLayer: 38,
        deadWraps: 10,
        targetTravelFeet: 93.0,
      );

      final uniformRes = HoistCalculator.calculate(base);
      expect(uniformRes.layers[0].wrapsCapacity, 38);
      expect(uniformRes.layers[1].wrapsCapacity, 38);
      expect(
        uniformRes.layers[0].fullLayerRiseFeet,
        closeTo(38 * uniformRes.layers[0].blockRiseFeetPerWrap, 1e-9),
      );
      // Layer 1 has 28 active wraps (38 - 10) -> ~23.50 ft
      // Layer 2 has 38 wraps -> ~34.48 ft (cum ~57.98 ft)
      // Layer 3 has 38 wraps -> ~37.06 ft (cum ~95.04 ft > 93 ft) -> ends on Layer 3!
      expect(uniformRes.standTravel.startingLayer, 1);
      expect(uniformRes.standTravel.endingLayer, 3);
      expect(uniformRes.standTravel.segments[0].wrapsUsed, closeTo(28.0, 1e-9));
      expect(uniformRes.standTravel.segments[1].wrapsUsed, closeTo(38.0, 1e-9));

      final altRes = HoistCalculator.calculate(
        base.copyWith(lebusAlternatingWraps: true),
      );
      expect(altRes.layers[0].wrapsCapacity, 38);
      expect(altRes.layers[1].wrapsCapacity, 37);
      expect(altRes.layers[2].wrapsCapacity, 38);
      expect(altRes.standTravel.segments[1].wrapsUsed, closeTo(37.0, 1e-9));
    });

    test('Two-way simulator round-trip: Height -> Revolutions -> Height matches to 1e-9', () {
      final config = HoistConfig.defaultSample().copyWith(
        wrapsPerLayer: 38,
        deadWraps: 12,
        targetTravelFeet: 93.0,
      );

      final byHeight = HoistCalculator.simulateStandTravel(config);
      final byRevs = HoistCalculator.simulateByRevolutions(
        config.copyWith(targetRevolutions: byHeight.totalRevolutions),
      );

      expect(byRevs.achievedTravelFeet, closeTo(93.0, 1e-9));
      expect(byRevs.endingLayer, byHeight.endingLayer);
      expect(byRevs.endingWrapOnLayer, closeTo(byHeight.endingWrapOnLayer, 1e-9));
      expect(byRevs.totalFastLineFeet, closeTo(byHeight.totalFastLineFeet, 1e-9));
    });

    test('NumberParser normalizes Arabic-Indic and Persian digits and decimal separators', () {
      expect(NumberParser.parseInt('٣٨'), 38);
      expect(NumberParser.parseInt('١٠'), 10);
      expect(NumberParser.parseDouble('٩٣٫٥'), 93.5);
      expect(NumberParser.parseDouble('٨,٠'), 8.0);
      expect(NumberParser.parseInt('۳۸'), 38);
      expect(NumberParser.parseDouble('1.5'), 1.5);
    });

    test('UpdateChecker semantic version comparison works accurately', () {
      expect(UpdateChecker.isNewerVersion('v1.2.0', '1.1.0'), isTrue);
      expect(UpdateChecker.isNewerVersion('v2.0.0', '1.9.9'), isTrue);
      expect(UpdateChecker.isNewerVersion('v1.2.0', '1.2.0'), isFalse);
      expect(UpdateChecker.isNewerVersion('v1.1.0', '1.2.0'), isFalse);
    });
  });
}
