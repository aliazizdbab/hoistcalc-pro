import 'package:material_ui/material_ui.dart';
import '../engine/hoist_calculator.dart';
import '../l10n/app_strings.dart';
import '../models/hoist_models.dart';
import '../theme/app_theme.dart';
import '../utils/number_parser.dart';

class StandTravelSimulatorView extends StatefulWidget {
  final HoistCalculationResult result;
  final AppStrings strings;
  final ValueChanged<int> onWrapsPerLayerChanged;
  final ValueChanged<bool> onLebusAlternatingChanged;
  final ValueChanged<int> onDeadWrapsChanged;
  final ValueChanged<double> onTargetTravelFeetChanged;
  final ValueChanged<double> onTargetRevolutionsChanged;

  const StandTravelSimulatorView({
    super.key,
    required this.result,
    required this.strings,
    required this.onWrapsPerLayerChanged,
    required this.onLebusAlternatingChanged,
    required this.onDeadWrapsChanged,
    required this.onTargetTravelFeetChanged,
    required this.onTargetRevolutionsChanged,
  });

  @override
  State<StandTravelSimulatorView> createState() =>
      _StandTravelSimulatorViewState();
}

class _StandTravelSimulatorViewState extends State<StandTravelSimulatorView> {
  late final TextEditingController _wrapsCtrl;
  late final TextEditingController _deadWrapsCtrl;
  late final TextEditingController _targetHeightCtrl;
  late final TextEditingController _targetRevsCtrl;

  SimulatorMode _mode = SimulatorMode.byTargetHeight;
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
    _targetHeightCtrl = TextEditingController(
      text: widget.result.config.targetTravelFeet.toStringAsFixed(1),
    );
    _targetRevsCtrl = TextEditingController(
      text: widget.result.config.targetRevolutions.toStringAsFixed(1),
    );
  }

  @override
  void didUpdateWidget(covariant StandTravelSimulatorView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final cfg = widget.result.config;

    if (oldWidget.result.config.wrapsPerLayer != cfg.wrapsPerLayer) {
      if (NumberParser.parseInt(_wrapsCtrl.text) != cfg.wrapsPerLayer) {
        _wrapsCtrl.text = cfg.wrapsPerLayer.toString();
      }
    }
    if (oldWidget.result.config.deadWraps != cfg.deadWraps) {
      if (NumberParser.parseInt(_deadWrapsCtrl.text) != cfg.deadWraps) {
        _deadWrapsCtrl.text = cfg.deadWraps.toString();
      }
    }
    if ((oldWidget.result.config.targetTravelFeet - cfg.targetTravelFeet).abs() >
        0.01) {
      final expected = _travelUnit == TravelUnit.ft
          ? cfg.targetTravelFeet
          : HoistCalculator.feetToMeters(cfg.targetTravelFeet);
      final currentParsed = NumberParser.parseDouble(_targetHeightCtrl.text);
      if (currentParsed == null || (currentParsed - expected).abs() > 0.05) {
        _targetHeightCtrl.text = expected.toStringAsFixed(1);
      }
    }
    if ((oldWidget.result.config.targetRevolutions - cfg.targetRevolutions)
            .abs() >
        0.01) {
      final currentParsed = NumberParser.parseDouble(_targetRevsCtrl.text);
      if (currentParsed == null ||
          (currentParsed - cfg.targetRevolutions).abs() > 0.05) {
        _targetRevsCtrl.text = cfg.targetRevolutions.toStringAsFixed(1);
      }
    }
  }

  @override
  void dispose() {
    _wrapsCtrl.dispose();
    _deadWrapsCtrl.dispose();
    _targetHeightCtrl.dispose();
    _targetRevsCtrl.dispose();
    super.dispose();
  }

  void _setWraps(int value) {
    final safe = value.clamp(1, 200);
    _wrapsCtrl.text = safe.toString();
    widget.onWrapsPerLayerChanged(safe);
  }

  void _setDeadWraps(int value) {
    final safe = value.clamp(0, 500);
    _deadWrapsCtrl.text = safe.toString();
    widget.onDeadWrapsChanged(safe);
  }

  void _setTargetQuickFeet(double feet) {
    widget.onTargetTravelFeetChanged(feet);
    final display = _travelUnit == TravelUnit.ft
        ? feet
        : HoistCalculator.feetToMeters(feet);
    _targetHeightCtrl.text = display.toStringAsFixed(1);
  }

  void _setTargetQuickRevs(double revs) {
    widget.onTargetRevolutionsChanged(revs);
    _targetRevsCtrl.text = revs.toStringAsFixed(1);
  }

  void _toggleTravelUnit(TravelUnit newUnit) {
    if (newUnit == _travelUnit) return;
    setState(() {
      _travelUnit = newUnit;
      final ft = widget.result.config.targetTravelFeet;
      final display =
          newUnit == TravelUnit.ft ? ft : HoistCalculator.feetToMeters(ft);
      _targetHeightCtrl.text = display.toStringAsFixed(1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final cfg = widget.result.config;
    final sim = _mode == SimulatorMode.byTargetHeight
        ? widget.result.standTravel
        : widget.result.revolutionTravel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Active Rig Parameters Banner (confirms simulator uses all exact rig inputs)
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cyan.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.tune_rounded,
                    size: 16,
                    color: AppColors.cyan,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    s.activeRigBanner,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cyan,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _ActiveSpecBadge(
                    'D: ${cfg.bareDrumDiameterInches.toStringAsFixed(2)}"',
                  ),
                  _ActiveSpecBadge(
                    'C: ${cfg.bareDrumCircumferenceFeet.toStringAsFixed(2)} ft',
                  ),
                  _ActiveSpecBadge(
                    'd: ${cfg.wireDiameterInches.toStringAsFixed(3)}"',
                  ),
                  _ActiveSpecBadge('N: ${cfg.linesStrung}'),
                  _ActiveSpecBadge(
                    cfg.spoolingPattern == SpoolingPattern.lebus
                        ? 'Lebus'
                        : 'Smooth',
                  ),
                  _ActiveSpecBadge(
                    'W₁: ${cfg.wrapsPerLayer}',
                    highlight: true,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Mode Switcher: Height -> Revs  vs  Revs -> Height
        SegmentedButton<SimulatorMode>(
          segments: [
            ButtonSegment(
              value: SimulatorMode.byTargetHeight,
              icon: const Icon(Icons.height_rounded, size: 18),
              label: Text(s.modeHeightToRevs),
            ),
            ButtonSegment(
              value: SimulatorMode.byRevolutions,
              icon: const Icon(Icons.rotate_right_rounded, size: 18),
              label: Text(s.modeRevsToHeight),
            ),
          ],
          selected: {_mode},
          onSelectionChanged: (set) => setState(() => _mode = set.first),
        ),
        const SizedBox(height: 12),

        // Simulation Output Hero Card
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.amber.withValues(alpha: 0.55),
              width: 1.4,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.analytics_rounded,
                    color: AppColors.amber,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.simulatorTitle,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _mode == SimulatorMode.byTargetHeight
                        ? _SimStatTile(
                            label: s.totalRevolutions,
                            value: sim.totalRevolutions.toStringAsFixed(2),
                            subValue: s.revsUnit,
                            accent: AppColors.cyan,
                          )
                        : _SimStatTile(
                            label: s.achievedBlockTravel,
                            value:
                                '${sim.achievedTravelFeet.toStringAsFixed(2)} ft',
                            subValue:
                                '${sim.achievedTravelMeters.toStringAsFixed(2)} m • ${sim.achievedTravelCm.toStringAsFixed(0)} cm',
                            accent: AppColors.cyan,
                          ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SimStatTile(
                      label: s.startEndLayer,
                      value: 'L${sim.startingLayer} → L${sim.endingLayer}',
                      subValue:
                          '${s.wrapShort}${sim.startingWrapOnLayer.toStringAsFixed(0)} → ${s.wrapShort}${sim.endingWrapOnLayer.toStringAsFixed(1)}',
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
                subValue: _mode == SimulatorMode.byTargetHeight
                    ? '${s.targetTravel}: ${sim.achievedTravelFeet.toStringAsFixed(1)} ft (${sim.achievedTravelMeters.toStringAsFixed(2)} m)'
                    : '${s.totalRevolutions}: ${sim.totalRevolutions.toStringAsFixed(2)} ${s.revsUnit}',
                accent: AppColors.safeGreen,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Inputs Card (Full-width, non-truncated labels + glove-friendly steppers)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Target Height OR Target Revolutions
                if (_mode == SimulatorMode.byTargetHeight) ...[
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _targetHeightCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: AppTheme.monoReadout.copyWith(fontSize: 17),
                          decoration: InputDecoration(
                            labelText: s.targetTravel,
                            suffixText:
                                _travelUnit == TravelUnit.ft ? 'ft' : 'm',
                          ),
                          onChanged: (val) {
                            final parsed = NumberParser.parseDouble(val);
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
                        onSelectionChanged: (set) =>
                            _toggleTravelUnit(set.first),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final presetFt in [30.0, 60.0, 90.0, 93.0, 120.0])
                        ChoiceChip(
                          label: Text('${presetFt.toInt()} ft'),
                          selected:
                              (cfg.targetTravelFeet - presetFt).abs() < 0.1,
                          onSelected: (_) => _setTargetQuickFeet(presetFt),
                        ),
                    ],
                  ),
                ] else ...[
                  TextField(
                    controller: _targetRevsCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: AppTheme.monoReadout.copyWith(fontSize: 17),
                    decoration: InputDecoration(
                      labelText: s.targetRevolutions,
                      suffixText: s.revsUnit,
                    ),
                    onChanged: (val) {
                      final parsed = NumberParser.parseDouble(val);
                      if (parsed != null && parsed >= 0) {
                        widget.onTargetRevolutionsChanged(parsed);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final presetRevs in [10.0, 25.0, 38.0, 50.0, 100.0])
                        ChoiceChip(
                          label: Text('${presetRevs.toInt()} ${s.revsUnit}'),
                          selected:
                              (cfg.targetRevolutions - presetRevs).abs() < 0.1,
                          onSelected: (_) => _setTargetQuickRevs(presetRevs),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 16),

                // 2. Wraps on Layer 1 (full width + steppers + quick chips including 38!)
                Text(
                  s.wrapsOnLayer1,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _StepperButton(
                      icon: Icons.remove_rounded,
                      onPressed: () => _setWraps(cfg.wrapsPerLayer - 1),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _wrapsCtrl,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: AppTheme.monoReadout.copyWith(
                          fontSize: 18,
                          color: AppColors.cyan,
                        ),
                        decoration: InputDecoration(
                          suffixText: s.wrapsUnit,
                        ),
                        onChanged: (val) {
                          final parsed = NumberParser.parseInt(val);
                          if (parsed != null && parsed >= 1) {
                            widget.onWrapsPerLayerChanged(parsed);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    _StepperButton(
                      icon: Icons.add_rounded,
                      onPressed: () => _setWraps(cfg.wrapsPerLayer + 1),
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
                        label: Text('$w'),
                        selected: cfg.wrapsPerLayer == w,
                        onSelected: (_) => _setWraps(w),
                      ),
                  ],
                ),
                const SizedBox(height: 14),

                // 3. Dead / Initial Wraps on Drum
                Text(
                  s.deadWrapsLabel,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _StepperButton(
                      icon: Icons.remove_rounded,
                      onPressed: () => _setDeadWraps(cfg.deadWraps - 1),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _deadWrapsCtrl,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: AppTheme.monoReadout.copyWith(fontSize: 18),
                        decoration: InputDecoration(
                          suffixText: s.wrapsUnit,
                        ),
                        onChanged: (val) {
                          final parsed = NumberParser.parseInt(val);
                          if (parsed != null && parsed >= 0) {
                            widget.onDeadWrapsChanged(parsed);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    _StepperButton(
                      icon: Icons.add_rounded,
                      onPressed: () => _setDeadWraps(cfg.deadWraps + 1),
                    ),
                  ],
                ),
                if (cfg.spoolingPattern == SpoolingPattern.lebus) ...[
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: AppColors.cyan,
                    title: Text(
                      s.lebusAlternatingTitle,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      s.lebusAlternatingSubtitle,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    value: cfg.lebusAlternatingWraps,
                    onChanged: widget.onLebusAlternatingChanged,
                  ),
                ],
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
                    final share = sim.achievedTravelFeet > 0
                        ? (seg.blockRiseFeet / sim.achievedTravelFeet)
                            .clamp(0.0, 1.0)
                        : 0.0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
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
                                  'L${seg.layerNumber} (${seg.layerCapacity}W)',
                                  style: AppTheme.monoReadout.copyWith(
                                    fontSize: 12,
                                    color: AppColors.cyan,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${seg.startWrapOnLayer.toStringAsFixed(0)}→${seg.endWrapOnLayer.toStringAsFixed(1)} (${seg.wrapsUsed.toStringAsFixed(2)} ${s.wrapsUnit})',
                                  style: AppTheme.monoReadout.copyWith(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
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
                              valueColor:
                                  const AlwaysStoppedAnimation(AppColors.cyan),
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

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _StepperButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 50,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: AppColors.surfaceElevated,
        ),
        child: Icon(icon, color: AppColors.cyan),
      ),
    );
  }
}

class _ActiveSpecBadge extends StatelessWidget {
  final String text;
  final bool highlight;

  const _ActiveSpecBadge(this.text, {this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.amber.withValues(alpha: 0.18)
            : AppColors.background,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: highlight ? AppColors.amber : AppColors.border,
        ),
      ),
      child: Text(
        text,
        style: AppTheme.monoReadout.copyWith(
          fontSize: 11.5,
          color: highlight ? AppColors.amber : AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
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
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
            ),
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
