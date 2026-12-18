import 'package:material_ui/material_ui.dart';
import '../engine/hoist_calculator.dart';
import '../l10n/app_strings.dart';
import '../models/hoist_models.dart';
import '../services/preset_storage.dart';
import '../services/report_exporter.dart';
import '../services/update_checker.dart';
import '../theme/app_theme.dart';
import '../utils/number_parser.dart';
import '../widgets/drum_cross_section.dart';
import '../widgets/hero_summary_card.dart';
import '../widgets/multi_layer_table.dart';
import '../widgets/presets_manager_view.dart';
import '../widgets/stand_travel_simulator.dart';

class HoistHomeScreen extends StatefulWidget {
  final AppLanguage language;
  final VoidCallback onToggleLanguage;

  const HoistHomeScreen({
    super.key,
    required this.language,
    required this.onToggleLanguage,
  });

  @override
  State<HoistHomeScreen> createState() => _HoistHomeScreenState();
}

class _HoistHomeScreenState extends State<HoistHomeScreen> {
  final PresetStorage _storage = PresetStorage();

  int _selectedTab = 0;
  HoistConfig _config = HoistConfig.defaultSample();
  List<RigPreset> _presets = PresetStorage.defaultPresets();

  // Drum geometry input state
  DrumInputMode _drumInputMode = DrumInputMode.circumference;
  CircumferenceUnit _circUnit = CircumferenceUnit.ft;
  DiameterUnit _drumDiamUnit = DiameterUnit.inch;
  late final TextEditingController _drumInputCtrl;

  // Wire diameter input state
  DiameterUnit _wireUnit = DiameterUnit.inch;
  late final TextEditingController _wireInputCtrl;

  // Drum wraps / dead wraps controllers on main calculator tab
  late final TextEditingController _calcWrapsCtrl;
  late final TextEditingController _calcDeadWrapsCtrl;

  // Reeving mode state
  ReevingInputMode _reevingMode = ReevingInputMode.lines;

  // 2D diagram active layers
  int _diagramLayers = 4;

  // Optional GitHub Releases update state
  bool _checkingUpdate = false;
  UpdateCheckResult? _availableUpdate;

  @override
  void initState() {
    super.initState();
    _drumInputCtrl = TextEditingController(
      text: _formatDrumInputValue(),
    );
    _wireInputCtrl = TextEditingController(
      text: _formatWireInputValue(),
    );
    _calcWrapsCtrl = TextEditingController(
      text: _config.wrapsPerLayer.toString(),
    );
    _calcDeadWrapsCtrl = TextEditingController(
      text: _config.deadWraps.toString(),
    );
    _loadPresets();
    _checkForUpdates(silent: true);
  }

  Future<void> _checkForUpdates({required bool silent}) async {
    if (_checkingUpdate) return;
    setState(() => _checkingUpdate = true);

    final res = await UpdateChecker.checkForUpdate();
    if (!mounted) return;

    setState(() {
      _checkingUpdate = false;
      if (res.status == UpdateStatus.updateAvailable) {
        _availableUpdate = res;
      }
    });

    final s = AppStrings(widget.language);
    if (res.status == UpdateStatus.updateAvailable) {
      await _showUpdateDialog(res);
    } else if (!silent) {
      final msg = res.status == UpdateStatus.upToDate
          ? '${s.upToDateMessage} (v${res.currentVersion})'
          : s.offlineUpdateMessage;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<void> _showUpdateDialog(UpdateCheckResult update) async {
    final s = AppStrings(widget.language);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Row(
          children: [
            const Icon(Icons.system_update_rounded, color: AppColors.amber),
            const SizedBox(width: 8),
            Expanded(child: Text(s.updateAvailableTitle)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${s.currentVersionLabel}: v${update.currentVersion}',
              style: AppTheme.monoReadout.copyWith(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${s.latestVersionLabel}: v${update.latestVersion}',
              style: AppTheme.monoReadout.copyWith(
                fontSize: 14,
                color: AppColors.cyan,
              ),
            ),
            if (update.releaseNotes != null &&
                update.releaseNotes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  update.releaseNotes!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.later),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final url = update.downloadUrl ?? UpdateChecker.releasesWebUrl;
              await UpdateChecker.openDownloadUrl(url);
            },
            icon: const Icon(Icons.download_rounded, size: 18),
            label: Text(s.downloadUpdateApk),
          ),
        ],
      ),
    );
  }

  Future<void> _loadPresets() async {
    final loaded = await _storage.loadPresets();
    if (!mounted) return;
    setState(() => _presets = loaded);
  }

  @override
  void dispose() {
    _drumInputCtrl.dispose();
    _wireInputCtrl.dispose();
    _calcWrapsCtrl.dispose();
    _calcDeadWrapsCtrl.dispose();
    super.dispose();
  }

  String _formatDrumInputValue() {
    if (_drumInputMode == DrumInputMode.circumference) {
      final val = _circUnit == CircumferenceUnit.ft
          ? _config.bareDrumCircumferenceFeet
          : _config.bareDrumCircumferenceMeters;
      return val.toStringAsFixed(3);
    } else {
      final val = _drumDiamUnit == DiameterUnit.inch
          ? _config.bareDrumDiameterInches
          : _config.bareDrumDiameterMm;
      return val.toStringAsFixed(_drumDiamUnit == DiameterUnit.inch ? 2 : 1);
    }
  }

  String _formatWireInputValue() {
    final val = _wireUnit == DiameterUnit.inch
        ? _config.wireDiameterInches
        : _config.wireDiameterMm;
    return val.toStringAsFixed(_wireUnit == DiameterUnit.inch ? 3 : 2);
  }

  void _syncInputControllers() {
    _drumInputCtrl.text = _formatDrumInputValue();
    _wireInputCtrl.text = _formatWireInputValue();
    _calcWrapsCtrl.text = _config.wrapsPerLayer.toString();
    _calcDeadWrapsCtrl.text = _config.deadWraps.toString();
  }

  void _onDrumTextChanged(String raw) {
    final parsed = NumberParser.parseDouble(raw);
    if (parsed == null || parsed <= 0) return;

    double newBareDiamIn;
    if (_drumInputMode == DrumInputMode.circumference) {
      newBareDiamIn =
          HoistCalculator.diameterInchesFromCircumference(parsed, _circUnit);
    } else {
      newBareDiamIn = _drumDiamUnit == DiameterUnit.inch
          ? parsed
          : HoistCalculator.mmToInches(parsed);
    }

    setState(() {
      _config = _config.copyWith(bareDrumDiameterInches: newBareDiamIn);
    });
  }

  void _onWireTextChanged(String raw) {
    final parsed = NumberParser.parseDouble(raw);
    if (parsed == null || parsed <= 0) return;

    final newWireIn = _wireUnit == DiameterUnit.inch
        ? parsed
        : HoistCalculator.mmToInches(parsed);

    setState(() {
      _config = _config.copyWith(wireDiameterInches: newWireIn);
    });
  }

  void _selectStandardWire(double inches) {
    setState(() {
      _config = _config.copyWith(wireDiameterInches: inches);
      _wireInputCtrl.text = _formatWireInputValue();
    });
  }

  void _updateWrapsPerLayer(int value, {bool syncCalcCtrl = true}) {
    final safe = value.clamp(1, 200);
    setState(() {
      _config = _config.copyWith(wrapsPerLayer: safe);
      if (syncCalcCtrl) {
        _calcWrapsCtrl.text = safe.toString();
      }
    });
  }

  void _updateDeadWraps(int value, {bool syncCalcCtrl = true}) {
    final safe = value.clamp(0, 500);
    setState(() {
      _config = _config.copyWith(deadWraps: safe);
      if (syncCalcCtrl) {
        _calcDeadWrapsCtrl.text = safe.toString();
      }
    });
  }

  Future<void> _savePreset(String name) async {
    final newPreset = RigPreset(
      id: 'rig_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      config: _config,
      updatedAt: DateTime.now(),
    );
    final updated = [newPreset, ..._presets];
    setState(() => _presets = updated);
    await _storage.savePresets(updated);
    if (!mounted) return;
    final s = AppStrings(widget.language);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.presetSaved)),
    );
  }

  Future<void> _deletePreset(String id) async {
    final updated = _presets.where((p) => p.id != id).toList();
    setState(() => _presets = updated);
    await _storage.savePresets(updated);
  }

  void _loadPreset(RigPreset preset) {
    setState(() {
      _config = preset.config;
      _syncInputControllers();
      _selectedTab = 0;
    });
    final s = AppStrings(widget.language);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${s.presetLoaded}: ${preset.name}')),
    );
  }

  Future<void> _showExportSheet(HoistCalculationResult result) async {
    final s = AppStrings(widget.language);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.exportTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  try {
                    await ReportExporter.sharePdf(result);
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${s.exportFailed}: $e')),
                    );
                  }
                },
                icon: const Icon(Icons.picture_as_pdf_rounded),
                label: Text(s.exportPdf),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  try {
                    await ReportExporter.shareFormattedText(result);
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${s.exportFailed}: $e')),
                    );
                  }
                },
                icon: const Icon(Icons.share_rounded),
                label: Text(s.shareText),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.language);
    final result = HoistCalculator.calculate(_config, layerCount: 6);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.precision_manufacturing_rounded,
                  color: AppColors.amber,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    s.appTitle,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              '${s.appSubtitle} • ${s.offlineBadge}',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _checkingUpdate
                ? null
                : () => _checkForUpdates(silent: false),
            tooltip: s.checkUpdates,
            icon: _checkingUpdate
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.amber,
                    ),
                  )
                : Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(
                        Icons.system_update_rounded,
                        color: AppColors.amber,
                      ),
                      if (_availableUpdate != null)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: AppColors.safeGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          IconButton(
            onPressed: () => _showExportSheet(result),
            icon: const Icon(Icons.ios_share_rounded, color: AppColors.cyan),
            tooltip: s.exportTitle,
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 10),
            child: TextButton(
              onPressed: widget.onToggleLanguage,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.surfaceElevated,
                foregroundColor: AppColors.amber,
                minimumSize: const Size(52, 36),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: AppColors.border),
                ),
              ),
              child: Text(
                s.isAr ? 'EN' : 'عربي',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
          child: switch (_selectedTab) {
            0 => _buildCalculatorTab(s, result),
            1 => _buildLayersTab(s, result),
            2 => StandTravelSimulatorView(
                result: result,
                strings: s,
                onWrapsPerLayerChanged: (v) => _updateWrapsPerLayer(v),
                onLebusAlternatingChanged: (v) => setState(
                  () => _config = _config.copyWith(lebusAlternatingWraps: v),
                ),
                onDeadWrapsChanged: (v) => _updateDeadWraps(v),
                onTargetTravelFeetChanged: (v) => setState(
                  () => _config = _config.copyWith(targetTravelFeet: v),
                ),
                onTargetRevolutionsChanged: (v) => setState(
                  () => _config = _config.copyWith(targetRevolutions: v),
                ),
              ),
            _ => PresetsManagerView(
                presets: _presets,
                strings: s,
                onLoadPreset: _loadPreset,
                onDeletePreset: _deletePreset,
                onSaveCurrentAsPreset: _savePreset,
              ),
          },
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (idx) => setState(() => _selectedTab = idx),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.calculate_outlined),
            selectedIcon: const Icon(Icons.calculate_rounded),
            label: s.navCalculator,
          ),
          NavigationDestination(
            icon: const Icon(Icons.layers_outlined),
            selectedIcon: const Icon(Icons.layers_rounded),
            label: s.navLayers,
          ),
          NavigationDestination(
            icon: const Icon(Icons.height_rounded),
            selectedIcon: const Icon(Icons.height_rounded),
            label: s.navSimulator,
          ),
          NavigationDestination(
            icon: const Icon(Icons.bookmarks_outlined),
            selectedIcon: const Icon(Icons.bookmarks_rounded),
            label: s.navPresets,
          ),
        ],
      ),
    );
  }

  Widget _buildCalculatorTab(AppStrings s, HoistCalculationResult result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HeroSummaryCard(result: result, strings: s),
        const SizedBox(height: 14),
        _buildDrumGeometryCard(s),
        const SizedBox(height: 12),
        _buildDrumWrapsCard(s),
        const SizedBox(height: 12),
        _buildWireDiameterCard(s),
        const SizedBox(height: 12),
        _buildReevingCard(s),
        const SizedBox(height: 12),
        _buildSpoolingPatternCard(s),
      ],
    );
  }

  Widget _buildLayersTab(AppStrings s, HoistCalculationResult result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DrumCrossSectionCard(
          result: result,
          activeLayers: _diagramLayers,
          onLayersChanged: (v) => setState(() => _diagramLayers = v),
          strings: s,
        ),
        const SizedBox(height: 14),
        MultiLayerTableCard(result: result, strings: s),
      ],
    );
  }

  Widget _buildDrumGeometryCard(AppStrings s) {
    final isCirc = _drumInputMode == DrumInputMode.circumference;
    final syncedText = isCirc
        ? '${s.syncedDiameter}: ${_config.bareDrumDiameterInches.toStringAsFixed(2)} in (${_config.bareDrumDiameterMm.toStringAsFixed(1)} mm)'
        : '${s.syncedCircumference}: ${_config.bareDrumCircumferenceFeet.toStringAsFixed(3)} ft (${_config.bareDrumCircumferenceMeters.toStringAsFixed(3)} m)';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.donut_large_rounded,
                  color: AppColors.cyan,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.drumGeometryTitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<DrumInputMode>(
                segments: [
                  ButtonSegment(
                    value: DrumInputMode.circumference,
                    label: Text(s.bareCircumference),
                  ),
                  ButtonSegment(
                    value: DrumInputMode.diameter,
                    label: Text(s.bareDiameter),
                  ),
                ],
                selected: {_drumInputMode},
                onSelectionChanged: (set) {
                  setState(() {
                    _drumInputMode = set.first;
                    _drumInputCtrl.text = _formatDrumInputValue();
                  });
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _drumInputCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    style: AppTheme.monoReadout.copyWith(fontSize: 17),
                    decoration: InputDecoration(
                      labelText: isCirc ? s.bareCircumference : s.bareDiameter,
                      suffixText: isCirc
                          ? (_circUnit == CircumferenceUnit.ft ? 'ft' : 'm')
                          : (_drumDiamUnit == DiameterUnit.inch ? 'in' : 'mm'),
                    ),
                    onChanged: _onDrumTextChanged,
                  ),
                ),
                const SizedBox(width: 10),
                if (isCirc)
                  SegmentedButton<CircumferenceUnit>(
                    segments: const [
                      ButtonSegment(
                        value: CircumferenceUnit.ft,
                        label: Text('ft'),
                      ),
                      ButtonSegment(
                        value: CircumferenceUnit.m,
                        label: Text('m'),
                      ),
                    ],
                    selected: {_circUnit},
                    onSelectionChanged: (set) {
                      setState(() {
                        _circUnit = set.first;
                        _drumInputCtrl.text = _formatDrumInputValue();
                      });
                    },
                  )
                else
                  SegmentedButton<DiameterUnit>(
                    segments: const [
                      ButtonSegment(
                        value: DiameterUnit.inch,
                        label: Text('in'),
                      ),
                      ButtonSegment(
                        value: DiameterUnit.mm,
                        label: Text('mm'),
                      ),
                    ],
                    selected: {_drumDiamUnit},
                    onSelectionChanged: (set) {
                      setState(() {
                        _drumDiamUnit = set.first;
                        _drumInputCtrl.text = _formatDrumInputValue();
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                syncedText,
                style: AppTheme.monoReadout.copyWith(
                  fontSize: 12.5,
                  color: AppColors.cyan,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrumWrapsCard(AppStrings s) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.wrap_text_rounded,
                  color: AppColors.amber,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.drumCapacityTitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              s.wrapsOnLayer1,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                SizedBox(
                  width: 48,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () =>
                        _updateWrapsPerLayer(_config.wrapsPerLayer - 1),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: AppColors.surfaceElevated,
                    ),
                    child: const Icon(Icons.remove_rounded, color: AppColors.cyan),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _calcWrapsCtrl,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: AppTheme.monoReadout.copyWith(
                      fontSize: 18,
                      color: AppColors.amber,
                    ),
                    decoration: InputDecoration(
                      suffixText: s.wrapsUnit,
                    ),
                    onChanged: (val) {
                      final parsed = NumberParser.parseInt(val);
                      if (parsed != null && parsed >= 1) {
                        _updateWrapsPerLayer(parsed, syncCalcCtrl: false);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 48,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () =>
                        _updateWrapsPerLayer(_config.wrapsPerLayer + 1),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: AppColors.surfaceElevated,
                    ),
                    child: const Icon(Icons.add_rounded, color: AppColors.cyan),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final w in [20, 24, 28, 32, 36, 38, 42])
                  ChoiceChip(
                    label: Text(
                      '$w',
                      style: AppTheme.monoReadout.copyWith(
                        fontSize: 13,
                        color: _config.wrapsPerLayer == w
                            ? AppColors.amber
                            : AppColors.textPrimary,
                      ),
                    ),
                    selected: _config.wrapsPerLayer == w,
                    onSelected: (_) => _updateWrapsPerLayer(w),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              s.deadWrapsLabel,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                SizedBox(
                  width: 48,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () => _updateDeadWraps(_config.deadWraps - 1),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: AppColors.surfaceElevated,
                    ),
                    child: const Icon(Icons.remove_rounded, color: AppColors.cyan),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _calcDeadWrapsCtrl,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: AppTheme.monoReadout.copyWith(fontSize: 17),
                    decoration: InputDecoration(
                      suffixText: s.wrapsUnit,
                    ),
                    onChanged: (val) {
                      final parsed = NumberParser.parseInt(val);
                      if (parsed != null && parsed >= 0) {
                        _updateDeadWraps(parsed, syncCalcCtrl: false);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 48,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () => _updateDeadWraps(_config.deadWraps + 1),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: AppColors.surfaceElevated,
                    ),
                    child: const Icon(Icons.add_rounded, color: AppColors.cyan),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                '${s.estimatedDrumWidth}: ${_config.estimatedDrumWidthInches.toStringAsFixed(1)} in (${_config.estimatedDrumWidthMm.toStringAsFixed(0)} mm)',
                style: AppTheme.monoReadout.copyWith(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWireDiameterCard(AppStrings s) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.cable_rounded, color: AppColors.cyan, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.wireDiameterTitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kStandardWireSizes.map((wire) {
                final selected =
                    (_config.wireDiameterInches - wire.inches).abs() < 0.002;
                return ChoiceChip(
                  label: Text(
                    wire.label,
                    style: AppTheme.monoReadout.copyWith(
                      fontSize: 13.5,
                      color: selected ? AppColors.cyan : AppColors.textPrimary,
                    ),
                  ),
                  selected: selected,
                  onSelected: (_) => _selectStandardWire(wire.inches),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _wireInputCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    style: AppTheme.monoReadout.copyWith(fontSize: 16),
                    decoration: InputDecoration(
                      labelText: s.customWireDiameter,
                      suffixText: _wireUnit == DiameterUnit.inch ? 'in' : 'mm',
                    ),
                    onChanged: _onWireTextChanged,
                  ),
                ),
                const SizedBox(width: 10),
                SegmentedButton<DiameterUnit>(
                  segments: const [
                    ButtonSegment(value: DiameterUnit.inch, label: Text('in')),
                    ButtonSegment(value: DiameterUnit.mm, label: Text('mm')),
                  ],
                  selected: {_wireUnit},
                  onSelectionChanged: (set) {
                    setState(() {
                      _wireUnit = set.first;
                      _wireInputCtrl.text = _formatWireInputValue();
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReevingCard(AppStrings s) {
    final isLines = _reevingMode == ReevingInputMode.lines;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.linear_scale_rounded,
                  color: AppColors.cyan,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.reevingTitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ReevingInputMode>(
                segments: [
                  ButtonSegment(
                    value: ReevingInputMode.lines,
                    label: Text(s.linesStrung),
                  ),
                  ButtonSegment(
                    value: ReevingInputMode.sheaves,
                    label: Text(s.blockSheaves),
                  ),
                ],
                selected: {_reevingMode},
                onSelectionChanged: (set) {
                  setState(() => _reevingMode = set.first);
                },
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kStandardLinesStrung.map((lines) {
                final sheaves = lines ~/ 2;
                final selected = _config.linesStrung == lines;
                final label = isLines ? '$lines' : '$sheaves (${lines}L)';
                return ChoiceChip(
                  label: Text(
                    label,
                    style: AppTheme.monoReadout.copyWith(
                      fontSize: 14,
                      color: selected ? AppColors.cyan : AppColors.textPrimary,
                    ),
                  ),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _config = _config.copyWith(linesStrung: lines);
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Text(
              '${s.sheavesFormulaHint}  •  N = ${_config.linesStrung} (${_config.travelingBlockSheaves} sheaves)',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpoolingPatternCard(AppStrings s) {
    final isLebus = _config.spoolingPattern == SpoolingPattern.lebus;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.grid_on_rounded,
                  color: AppColors.cyan,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.spoolingPatternTitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _PatternOptionTile(
              title: s.lebusTitle,
              subtitle: s.lebusSubtitle,
              selected: isLebus,
              onTap: () => setState(
                () => _config = _config.copyWith(
                  spoolingPattern: SpoolingPattern.lebus,
                ),
              ),
            ),
            const SizedBox(height: 8),
            _PatternOptionTile(
              title: s.smoothTitle,
              subtitle: s.smoothSubtitle,
              selected: !isLebus,
              onTap: () => setState(
                () => _config = _config.copyWith(
                  spoolingPattern: SpoolingPattern.smooth,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PatternOptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _PatternOptionTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.cyan.withValues(alpha: 0.14)
              : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.cyan : AppColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? AppColors.cyan : AppColors.textMuted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: selected ? AppColors.cyan : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
