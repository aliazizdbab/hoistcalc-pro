import 'dart:convert';
import 'dart:math' as math;

enum DrumInputMode { circumference, diameter }

enum CircumferenceUnit { ft, m }

enum DiameterUnit { inch, mm }

enum SpoolingPattern { lebus, smooth }

enum ReevingInputMode { lines, sheaves }

enum DrumRatioStatus { safe, warning, critical }

enum TravelUnit { ft, m }

class StandardWireSize {
  final String label;
  final double inches;

  const StandardWireSize(this.label, this.inches);
}

const List<StandardWireSize> kStandardWireSizes = [
  StandardWireSize('1"', 1.0),
  StandardWireSize('1 1/8"', 1.125),
  StandardWireSize('1 1/4"', 1.25),
  StandardWireSize('1 3/8"', 1.375),
  StandardWireSize('1 1/2"', 1.5),
  StandardWireSize('1 5/8"', 1.625),
  StandardWireSize('1 3/4"', 1.75),
];

const List<int> kStandardLinesStrung = [6, 8, 10, 12, 14, 16];

/// Immutable configuration representing a drilling rig drawworks setup.
class HoistConfig {
  final double bareDrumDiameterInches;
  final double wireDiameterInches;
  final int linesStrung;
  final SpoolingPattern spoolingPattern;
  final int wrapsPerLayer;
  final int deadWraps;
  final double targetTravelFeet;

  const HoistConfig({
    required this.bareDrumDiameterInches,
    required this.wireDiameterInches,
    required this.linesStrung,
    required this.spoolingPattern,
    this.wrapsPerLayer = 24,
    this.deadWraps = 10,
    this.targetTravelFeet = 93.0,
  });

  /// Default sample preset: Bare Circumference = 8.0 ft, Wire = 1 1/2", Lines = 10, Lebus Grooved.
  factory HoistConfig.defaultSample() {
    const bareCircFt = 8.0;
    const bareDiamIn = (bareCircFt * 12.0) / math.pi;
    return const HoistConfig(
      bareDrumDiameterInches: bareDiamIn,
      wireDiameterInches: 1.5,
      linesStrung: 10,
      spoolingPattern: SpoolingPattern.lebus,
      wrapsPerLayer: 24,
      deadWraps: 10,
      targetTravelFeet: 93.0,
    );
  }

  double get bareDrumCircumferenceFeet => (bareDrumDiameterInches * math.pi) / 12.0;
  double get bareDrumCircumferenceMeters => bareDrumCircumferenceFeet * 0.3048;
  double get bareDrumDiameterMm => bareDrumDiameterInches * 25.4;
  double get wireDiameterMm => wireDiameterInches * 25.4;
  int get travelingBlockSheaves => linesStrung ~/ 2;

  HoistConfig copyWith({
    double? bareDrumDiameterInches,
    double? wireDiameterInches,
    int? linesStrung,
    SpoolingPattern? spoolingPattern,
    int? wrapsPerLayer,
    int? deadWraps,
    double? targetTravelFeet,
  }) {
    return HoistConfig(
      bareDrumDiameterInches: bareDrumDiameterInches ?? this.bareDrumDiameterInches,
      wireDiameterInches: wireDiameterInches ?? this.wireDiameterInches,
      linesStrung: linesStrung ?? this.linesStrung,
      spoolingPattern: spoolingPattern ?? this.spoolingPattern,
      wrapsPerLayer: wrapsPerLayer ?? this.wrapsPerLayer,
      deadWraps: deadWraps ?? this.deadWraps,
      targetTravelFeet: targetTravelFeet ?? this.targetTravelFeet,
    );
  }

  Map<String, dynamic> toJson() => {
        'bareDrumDiameterInches': bareDrumDiameterInches,
        'wireDiameterInches': wireDiameterInches,
        'linesStrung': linesStrung,
        'spoolingPattern': spoolingPattern.name,
        'wrapsPerLayer': wrapsPerLayer,
        'deadWraps': deadWraps,
        'targetTravelFeet': targetTravelFeet,
      };

  factory HoistConfig.fromJson(Map<String, dynamic> json) {
    return HoistConfig(
      bareDrumDiameterInches: (json['bareDrumDiameterInches'] as num).toDouble(),
      wireDiameterInches: (json['wireDiameterInches'] as num).toDouble(),
      linesStrung: (json['linesStrung'] as num).toInt(),
      spoolingPattern: json['spoolingPattern'] == 'smooth'
          ? SpoolingPattern.smooth
          : SpoolingPattern.lebus,
      wrapsPerLayer: (json['wrapsPerLayer'] as num?)?.toInt() ?? 24,
      deadWraps: (json['deadWraps'] as num?)?.toInt() ?? 10,
      targetTravelFeet: (json['targetTravelFeet'] as num?)?.toDouble() ?? 93.0,
    );
  }
}

class LayerCalculation {
  final int layerNumber;
  final double pitchDiameterInches;
  final double pitchDiameterMm;
  final double fastLineFeetPerWrap;
  final double fastLineMetersPerWrap;
  final double blockRiseFeetPerWrap;
  final double blockRiseInchesPerWrap;
  final double blockRiseCmPerWrap;
  final double percentIncreaseOverLayer1;

  const LayerCalculation({
    required this.layerNumber,
    required this.pitchDiameterInches,
    required this.pitchDiameterMm,
    required this.fastLineFeetPerWrap,
    required this.fastLineMetersPerWrap,
    required this.blockRiseFeetPerWrap,
    required this.blockRiseInchesPerWrap,
    required this.blockRiseCmPerWrap,
    required this.percentIncreaseOverLayer1,
  });
}

class LayerTravelSegment {
  final int layerNumber;
  final double wrapsUsed;
  final double blockRiseFeet;
  final double fastLineFeet;

  const LayerTravelSegment({
    required this.layerNumber,
    required this.wrapsUsed,
    required this.blockRiseFeet,
    required this.fastLineFeet,
  });
}

class StandTravelResult {
  final double totalRevolutions;
  final int startingLayer;
  final int endingLayer;
  final double totalFastLineFeet;
  final double totalFastLineMeters;
  final double targetTravelFeet;
  final double targetTravelMeters;
  final List<LayerTravelSegment> segments;

  const StandTravelResult({
    required this.totalRevolutions,
    required this.startingLayer,
    required this.endingLayer,
    required this.totalFastLineFeet,
    required this.totalFastLineMeters,
    required this.targetTravelFeet,
    required this.targetTravelMeters,
    required this.segments,
  });
}

class HoistCalculationResult {
  final HoistConfig config;
  final List<LayerCalculation> layers;
  final double drumToRopeRatio;
  final DrumRatioStatus ratioStatus;
  final int idealMechanicalAdvantage;
  final int speedRatio;
  final StandTravelResult standTravel;

  const HoistCalculationResult({
    required this.config,
    required this.layers,
    required this.drumToRopeRatio,
    required this.ratioStatus,
    required this.idealMechanicalAdvantage,
    required this.speedRatio,
    required this.standTravel,
  });

  LayerCalculation get layer1 => layers.first;
}

class RigPreset {
  final String id;
  final String name;
  final HoistConfig config;
  final DateTime updatedAt;

  const RigPreset({
    required this.id,
    required this.name,
    required this.config,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'config': config.toJson(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory RigPreset.fromJson(Map<String, dynamic> json) {
    return RigPreset(
      id: json['id'] as String,
      name: json['name'] as String,
      config: HoistConfig.fromJson(json['config'] as Map<String, dynamic>),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  static String encodeList(List<RigPreset> presets) =>
      jsonEncode(presets.map((p) => p.toJson()).toList());

  static List<RigPreset> decodeList(String raw) {
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((item) => RigPreset.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
