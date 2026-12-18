import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../models/hoist_models.dart';
import '../theme/app_theme.dart';

class HeroSummaryCard extends StatelessWidget {
  final HoistCalculationResult result;
  final AppStrings strings;

  const HeroSummaryCard({
    super.key,
    required this.result,
    required this.strings,
  });

  Color _ratioColor(DrumRatioStatus status) {
    switch (status) {
      case DrumRatioStatus.safe:
        return AppColors.safeGreen;
      case DrumRatioStatus.warning:
        return AppColors.amber;
      case DrumRatioStatus.critical:
        return AppColors.criticalRed;
    }
  }

  String _ratioLabel(DrumRatioStatus status) {
    switch (status) {
      case DrumRatioStatus.safe:
        return strings.ratioSafe;
      case DrumRatioStatus.warning:
        return strings.ratioWarning;
      case DrumRatioStatus.critical:
        return strings.ratioCritical;
    }
  }

  IconData _ratioIcon(DrumRatioStatus status) {
    switch (status) {
      case DrumRatioStatus.safe:
        return Icons.verified_rounded;
      case DrumRatioStatus.warning:
        return Icons.warning_amber_rounded;
      case DrumRatioStatus.critical:
        return Icons.dangerous_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l1 = result.layer1;
    final ratioColor = _ratioColor(result.ratioStatus);

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF162432), Color(0xFF1A222C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.cyan.withValues(alpha: 0.45),
          width: 1.4,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.layer1RisePerWrap,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: AppColors.cyan,
                  ),
                ),
              ),
              // D/d Ratio Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: ratioColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: ratioColor, width: 1.2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_ratioIcon(result.ratioStatus), size: 15, color: ratioColor),
                    const SizedBox(width: 5),
                    Text(
                      'D/d ${result.drumToRopeRatio.toStringAsFixed(1)} • ${_ratioLabel(result.ratioStatus)}',
                      style: AppTheme.monoReadout.copyWith(
                        fontSize: 11.5,
                        color: ratioColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Primary 3-unit readout: ft, in, cm
          Row(
            children: [
              Expanded(
                child: _UnitReadoutBox(
                  value: l1.blockRiseFeetPerWrap.toStringAsFixed(3),
                  unit: 'ft',
                  accent: AppColors.cyan,
                  isPrimary: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _UnitReadoutBox(
                  value: l1.blockRiseInchesPerWrap.toStringAsFixed(2),
                  unit: 'in',
                  accent: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _UnitReadoutBox(
                  value: l1.blockRiseCmPerWrap.toStringAsFixed(2),
                  unit: 'cm',
                  accent: AppColors.amber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          // Secondary engineering metrics strip
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _MiniStat(
                label: strings.fastLineLabel,
                value: '${l1.fastLineFeetPerWrap.toStringAsFixed(2)} ft',
              ),
              _MiniStat(
                label: strings.mechanicalAdvantage,
                value: '${result.idealMechanicalAdvantage}:1',
              ),
              _MiniStat(
                label: strings.speedRatio,
                value: '${result.speedRatio}×',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UnitReadoutBox extends StatelessWidget {
  final String value;
  final String unit;
  final Color accent;
  final bool isPrimary;

  const _UnitReadoutBox({
    required this.value,
    required this.unit,
    required this.accent,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isPrimary ? AppColors.cyan.withValues(alpha: 0.6) : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTheme.monoReadout.copyWith(
                fontSize: isPrimary ? 24 : 20,
                color: accent,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              unit,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;

  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTheme.monoReadout.copyWith(
            fontSize: 13.5,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
