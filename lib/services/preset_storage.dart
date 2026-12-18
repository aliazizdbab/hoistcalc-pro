import 'package:shared_preferences/shared_preferences.dart';
import '../models/hoist_models.dart';

class PresetStorage {
  static const String _presetsKey = 'hoistcalc_rig_presets_v1';
  static const String _langKey = 'hoistcalc_language_v1';

  static List<RigPreset> defaultPresets() {
    return [
      RigPreset(
        id: 'default_sample_rig',
        name: 'Sample Rig - 8 ft Drum - 10 Lines - 1 1/2"',
        config: HoistConfig.defaultSample(),
        updatedAt: DateTime(2026, 1, 1),
      ),
      RigPreset(
        id: 'heavy_rig_12_lines',
        name: 'Deep Rig 2000HP - 36" Drum - 12 Lines - 1 1/2"',
        config: const HoistConfig(
          bareDrumDiameterInches: 36.0,
          wireDiameterInches: 1.5,
          linesStrung: 12,
          spoolingPattern: SpoolingPattern.lebus,
          wrapsPerLayer: 28,
          deadWraps: 12,
          targetTravelFeet: 93.0,
        ),
        updatedAt: DateTime(2026, 1, 1),
      ),
      RigPreset(
        id: 'workover_rig_8_lines',
        name: 'Workover Rig - 24" Drum - 8 Lines - 1 1/8"',
        config: const HoistConfig(
          bareDrumDiameterInches: 24.0,
          wireDiameterInches: 1.125,
          linesStrung: 8,
          spoolingPattern: SpoolingPattern.lebus,
          wrapsPerLayer: 22,
          deadWraps: 8,
          targetTravelFeet: 60.0,
        ),
        updatedAt: DateTime(2026, 1, 1),
      ),
    ];
  }

  Future<List<RigPreset>> loadPresets() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_presetsKey);
    if (raw == null || raw.isEmpty) {
      final defaults = defaultPresets();
      await savePresets(defaults);
      return defaults;
    }
    try {
      final decoded = RigPreset.decodeList(raw);
      return decoded.isEmpty ? defaultPresets() : decoded;
    } catch (_) {
      final defaults = defaultPresets();
      await savePresets(defaults);
      return defaults;
    }
  }

  Future<void> savePresets(List<RigPreset> presets) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_presetsKey, RigPreset.encodeList(presets));
  }

  Future<String> loadLanguageCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_langKey) ?? 'en';
  }

  Future<void> saveLanguageCode(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, code);
  }
}
