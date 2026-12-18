import 'dart:convert';
import 'dart:math' as math;

enum DrumInputMode { circumference, diameter }

enum CircumferenceUnit { ft, m }

enum DiameterUnit { inch, mm }

enum SpoolingPattern { lebus, smooth }

enum ReevingInputMode { lines, sheaves }

enum DrumRatioStatus { safe, warning, critical }

enum TravelUnit { ft, m }

enum SimulatorMode { byTargetHeight, byRevolutions }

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

  /// Wraps across the drum barrel on Layer 1 (e.g., 24, 32, 38).
  final int wrapsPerLayer;

  /// If true on Lebus drums, even layers have (wrapsPerLayer - 1) nested wraps.
  /// If false, all layers have uniform wrapsPerLayer.
  final bool lebusAlternatingWraps;

  /// Total wraps already spooled on the drum at the starting block position
  /// (e.g., dead wraps on Layer 1, or starting mid-spool on upper layers).
  final int deadWraps;

  /// Target block travel height (ft) for Height -> Revolutions simulation.
  final double targetTravelFeet;

  /// Target drum revolutions for Revolutions -> Height simulation.
  final double targetRevolutions;

  const HoistConfig({
    required this.bareDrumDiameterInches,
    required this.wireDiameterInches,
    required this.linesStrung,
    required this.spoolingPattern,
    this.wrapsPerLayer = 24,
    this.lebusAlternatingWraps = false,
    this.deadWraps = 10,
    this.targetTravelFeet = 93.0,
    this.targetRevolutions = 40.0,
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
      lebusAlternatingWraps: false,
      deadWraps: 10,
      targetTravelFeet: 93.0,
      targetRevolutions: 40.0,
    );
  }

  double get bareDrumCircumferenceFeet =>
      (bareDrumDiameterInches * math.pi) / 12.0;
  double get bareDrumCircumferenceMeters => bareDrumCircumferenceFeet * 0.3048;
  double get bareDrumDiameterMm => bareDrumDiameterInches * 25.4;
  double get wireDiameterMm => wireDiameterInches * 25.4;
  int get travelingBlockSheaves => linesStrung ~/ 2;

  /// Estimated drum flange-to-flange barrel width based on Layer 1 wraps * wire diameter.
  double get estimatedDrumWidthInches => wrapsPerLayer * wireDiameterInches;
  double get estimatedDrumWidthMm => estimatedDrumWidthInches * 25.4;

  /// Exact wrap capacity of a given 1-based layer.
  int wrapsCapacityForLayer(int layerNumber) {
    final base = math.max(1, wrapsPerLayer);
    if (spoolingPattern == SpoolingPattern.lebus &&
        lebusAlternatingWraps &&
        layerNumber.isEven &&
        base > 1) {
      return base - 1;
    }
    return base;
  }

  HoistConfig copyWith({
    double? bareDrumDiameterInches,
    double? wireDiameterInches,
    int? linesStrung,
    SpoolingPattern? spoolingPattern,
    int? wrapsPerLayer,
    bool? lebusAlternatingWraps,
    int? deadWraps,
    double? targetTravelFeet,
    double? targetRevolutions,
  }) {
    return HoistConfig(
      bareDrumDiameterInches:
          bareDrumDiameterInches ?? this.bareDrumDiameterInches,
      wireDiameterInches: wireDiameterInches ?? this.wireDiameterInches,
      linesStrung: linesStrung ?? this.linesStrung,
      spoolingPattern: spoolingPattern ?? this.spoolingPattern,
      wrapsPerLayer: wrapsPerLayer ?? this.wrapsPerLayer,
      lebusAlternatingWraps:
          lebusAlternatingWraps ?? this.lebusAlternatingWraps,
      deadWraps: deadWraps ?? this.deadWraps,
      targetTravelFeet: targetTravelFeet ?? this.targetTravelFeet,
      targetRevolutions: targetRevolutions ?? this.targetRevolutions,
    );
  }

  Map<String, dynamic> toJson() => {
        'bareDrumDiameterInches': bareDrumDiameterInches,
        'wireDiameterInches': wireDiameterInches,
        'linesStrung': linesStrung,
        'spoolingPattern': spoolingPattern.name,
        'wrapsPerLayer': wrapsPerLayer,
        'lebusAlternatingWraps': lebusAlternatingWraps,
        'deadWraps': deadWraps,
        'targetTravelFeet': targetTravelFeet,
        'targetRevolutions': targetRevolutions,
      };

  factory HoistConfig.fromJson(Map<String, dynamic> json) {
    return HoistConfig(
      bareDrumDiameterInches:
          (json['bareDrumDiameterInches'] as num).toDouble(),
      wireDiameterInches: (json['wireDiameterInches'] as num).toDouble(),
      linesStrung: (json['linesStrung'] as num).toInt(),
      spoolingPattern: json['spoolingPattern'] == 'smooth'
          ? SpoolingPattern.smooth
          : SpoolingPattern.lebus,
      wrapsPerLayer: (json['wrapsPerLayer'] as num?)?.toInt() ?? 24,
      lebusAlternatingWraps:
          (json['lebusAlternatingWraps'] as bool?) ?? false,
      deadWraps: (json['deadWraps'] as num?)?.toInt() ?? 10,
      targetTravelFeet:
          (json['targetTravelFeet'] as num?)?.toDouble() ?? 93.0,
      targetRevolutions:
          (json['targetRevolutions'] as num?)?.toDouble() ?? 40.0,
    );
  }
}

class LayerCalculation {
  final int layerNumber;
  final int wrapsCapacity;
  final double pitchDiameterInches;
  final double pitchDiameterMm;
  final double fastLineFeetPerWrap;
  final double fastLineMetersPerWrap;
  final double blockRiseFeetPerWrap;
  final double blockRiseInchesPerWrap;
  final double blockRiseCmPerWrap;
  final double fullLayerRiseFeet;
  final double fullLayerRiseMeters;
  final double percentIncreaseOverLayer1;

  const LayerCalculation({
    required this.layerNumber,
    required this.wrapsCapacity,
    required this.pitchDiameterInches,
    required this.pitchDiameterMm,
    required this.fastLineFeetPerWrap,
    required this.fastLineMetersPerWrap,
    required this.blockRiseFeetPerWrap,
    required this.blockRiseInchesPerWrap,
    required this.blockRiseCmPerWrap,
    required this.fullLayerRiseFeet,
    required this.fullLayerRiseMeters,
    required this.percentIncreaseOverLayer1,
  });
}

class LayerTravelSegment {
  final int layerNumber;
  final int layerCapacity;
  final double startWrapOnLayer;
  final double endWrapOnLayer;
  final double wrapsUsed;
  final double blockRiseFeet;
  final double blockRiseMeters;
  final double fastLineFeet;
  final double fastLineMeters;

  const LayerTravelSegment({
    required this.layerNumber,
    required this.layerCapacity,
    required this.startWrapOnLayer,
    required this.endWrapOnLayer,
    required this.wrapsUsed,
    required this.blockRiseFeet,
    required this.blockRiseMeters,
    required this.fastLineFeet,
    required this.fastLineMeters,
  });
}

class StandTravelResult {
  final double totalRevolutions;
  final int startingLayer;
  final double startingWrapOnLayer;
  final int endingLayer;
  final double endingWrapOnLayer;
  final double totalFastLineFeet;
  final double totalFastLineMeters;
  final double achievedTravelFeet;
  final double achievedTravelMeters;
  final double achievedTravelCm;
  final List<LayerTravelSegment> segments;

  const StandTravelResult({
    required this.totalRevolutions,
    required this.startingLayer,
    required this.startingWrapOnLayer,
    required this.endingLayer,
    required this.endingWrapOnLayer,
    required this.totalFastLineFeet,
    required this.totalFastLineMeters,
    required this.achievedTravelFeet,
    required this.achievedTravelMeters,
    required this.achievedTravelCm,
    required this.segments,
  });

  // Backward-compatible getters
  double get targetTravelFeet => achievedTravelFeet;
  double get targetTravelMeters => achievedTravelMeters;
}

class HoistCalculationResult {
  final HoistConfig config;
  final List<LayerCalculation> layers;
  final double drumToRopeRatio;
  final DrumRatioStatus ratioStatus;
  final int idealMechanicalAdvantage;
  final int speedRatio;
  final StandTravelResult standTravel;
  final StandTravelResult revolutionTravel;

  const HoistCalculationResult({
    required this.config,
    required this.layers,
    required this.drumToRopeRatio,
    required this.ratioStatus,
    required this.idealMechanicalAdvantage,
    required this.speedRatio,
    required this.standTravel,
    required this.revolutionTravel,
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
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
              DateTime.now(),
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
