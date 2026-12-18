import 'package:material_ui/material_ui.dart';
import '../engine/hoist_calculator.dart';
import '../l10n/app_strings.dart';
import '../models/hoist_models.dart';
import '../theme/app_theme.dart';

class StandTravelSimulatorView extends StatefulWidget {
  final HoistCalculationResult result;
  final AppStrings strings;
  final ValueChanged<int> onWrapsPerLayerChanged;
  final ValueChanged<int> onDeadWrapsChanged;
  final ValueChanged<double> onTargetTravelFeetChanged;

  const StandTravelSimulatorView({
    super.key,
    required this.result,
    required this.strings,
    required this.onWrapsPerLayerChanged,
    required this.onDeadWrapsChanged,
    required this.onTargetTravelFeetChanged,
  });

  @override
  State<StandTravelSimulatorView> createState() =>
      _StandTravelSimulatorViewState();
}

class _StandTravelSimulatorViewState extends State<StandTravelSimulatorView> {
  late final TextEditingController _wrapsCtrl;
  late final TextEditingController _deadWrapsCtrl;
  late final TextEditingController _targetCtrl;
  TravelUnit _travelUnit = TravelUnit.ft;

  @override
  void initState() {
    super.initState();
    _wrapsCtrl = TextEditingController(
      text: widget.result.config.wrapsPerLayer.toString(),
    );
    _deadWrapsCtrl = TextEditingController(
      text: widget.result.config.deadWraps.toString(),
    );
    _targetCtrl = TextEditingController(
      text: widget.result.config.targetTravelFeet.toStringAsFixed(1),
    );
  }

  @override
  void didUpdateWidget(covariant StandTravelSimulatorView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.result.config.wrapsPerLayer !=
        widget.result.config.wrapsPerLayer) {
      final parsed = int.tryParse(_wrapsCtrl.text);
      if (parsed != widget.result.config.wrapsPerLayer) {
        _wrapsCtrl.text = widget.result.config.wrapsPerLayer.toString();
      }
    }
    if (oldWidget.result.config.deadWraps != widget.result.config.deadWraps) {
      final parsed = int.tryParse(_deadWrapsCtrl.text);
      if (parsed != widget.result.config.deadWraps) {
        _deadWrapsCtrl.text = widget.result.config.deadWraps.toString();
      }
    }
  }

  @override
  void dispose() {
    _wrapsCtrl.dispose();
    _deadWrapsCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  void _setTargetQuickFeet(double feet) {
    widget.onTargetTravelFeetChanged(feet);
    final display = _travelUnit == TravelUnit.ft
        ? feet
        : HoistCalculator.feetToMeters(feet);
    _targetCtrl.text = display.toStringAsFixed(1);
  }

  void _toggleTravelUnit(TravelUnit newUnit) {
    if (newUnit == _travelUnit) return;
    setState(() {
      _travelUnit = newUnit;
      final ft = widget.result.config.targetTravelFeet;
      final display =
          newUnit == TravelUnit.ft ? ft : HoistCalculator.feetToMeters(ft);
      _targetCtrl.text = display.toStringAsFixed(1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final sim = widget.result.standTravel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Simulation Output Hero Card
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.amber.withValues(alpha: 0.5),
              width: 1.4,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.height_rounded, color: AppColors.amber, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    s.simulatorTitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _SimStatTile(
                      label: s.totalRevolutions,
                      value: sim.totalRevolutions.toStringAsFixed(2),
                      subValue: s.revsUnit,
                      accent: AppColors.cyan,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SimStatTile(
                      label: s.startEndLayer,
                      value: 'L${sim.startingLayer} → L${sim.endingLayer}',
                      subValue: '${sim.segments.length} ${s.colLayer}',
                      accent: AppColors.amber,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _SimStatTile(
                label: s.totalFastLinePulled,
                value:
                    '${sim.totalFastLineFeet.toStringAsFixed(1)} ft  /  ${sim.totalFastLineMeters.toStringAsFixed(2)} m',
                subValue:
                    '${s.targetTravel}: ${sim.targetTravelFeet.toStringAsFixed(1)} ft (${sim.targetTravelMeters.toStringAsFixed(2)} m)',
                accent: AppColors.safeGreen,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Inputs Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _wrapsCtrl,
                        keyboardType: TextInputType.number,
                        style: AppTheme.monoReadout.copyWith(fontSize: 16),
                        decoration: InputDecoration(
                          labelText: s.wrapsPerLayer,
                          suffixText: s.wrapsUnit,
                        ),
                        onChanged: (val) {
                          final parsed = int.tryParse(val);
                          if (parsed != null && parsed >= 1) {
                            widget.onWrapsPerLayerChanged(parsed);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _deadWrapsCtrl,
                        keyboardType: TextInputType.number,
                        style: AppTheme.monoReadout.copyWith(fontSize: 16),
                        decoration: InputDecoration(
                          labelText: s.deadWraps,
                          suffixText: s.wrapsUnit,
                        ),
                        onChanged: (val) {
                          final parsed = int.tryParse(val);
                          if (parsed != null && parsed >= 0) {
                            widget.onDeadWrapsChanged(parsed);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _targetCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: AppTheme.monoReadout.copyWith(fontSize: 16),
                        decoration: InputDecoration(
                          labelText: s.targetTravel,
                          suffixText: _travelUnit == TravelUnit.ft ? 'ft' : 'm',
                        ),
                        onChanged: (val) {
                          final parsed = double.tryParse(val);
                          if (parsed != null && parsed >= 0) {
                            final feet = _travelUnit == TravelUnit.ft
                                ? parsed
                                : HoistCalculator.metersToFeet(parsed);
                            widget.onTargetTravelFeetChanged(feet);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    SegmentedButton<TravelUnit>(
                      segments: const [
                        ButtonSegment(value: TravelUnit.ft, label: Text('ft')),
                        ButtonSegment(value: TravelUnit.m, label: Text('m')),
                      ],
                      selected: {_travelUnit},
                      onSelectionChanged: (set) => _toggleTravelUnit(set.first),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final presetFt in [30.0, 60.0, 90.0, 93.0, 120.0])
                      ChoiceChip(
                        label: Text('${presetFt.toInt()} ft'),
                        selected: (widget.result.config.targetTravelFeet - presetFt)
                                .abs() <
                            0.1,
                        onSelected: (_) => _setTargetQuickFeet(presetFt),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Wrap-by-wrap breakdown card
        if (sim.segments.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.spoolingBreakdown,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...sim.segments.map((seg) {
                    final share = sim.targetTravelFeet > 0
                        ? (seg.blockRiseFeet / sim.targetTravelFeet).clamp(0.0, 1.0)
                        : 0.0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceElevated,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'L${seg.layerNumber}',
                                  style: AppTheme.monoReadout.copyWith(
                                    fontSize: 12.5,
                                    color: AppColors.cyan,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '${seg.wrapsUsed.toStringAsFixed(2)} ${s.wrapsUnit}',
                                style: AppTheme.monoReadout.copyWith(fontSize: 13),
                              ),
                              const Spacer(),
                              Text(
                                '+${seg.blockRiseFeet.toStringAsFixed(2)} ft',
                                style: AppTheme.monoReadout.copyWith(
                                  fontSize: 13,
                                  color: AppColors.amber,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: share,
                              minHeight: 6,
                              backgroundColor: AppColors.surfaceElevated,
                              valueColor: const AlwaysStoppedAnimation(AppColors.cyan),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _SimStatTile extends StatelessWidget {
  final String label;
  final String value;
  final String subValue;
  final Color accent;

  const _SimStatTile({
    required this.label,
    required this.value,
    required this.subValue,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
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
            style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTheme.monoReadout.copyWith(
                fontSize: 20,
                color: accent,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subValue,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
