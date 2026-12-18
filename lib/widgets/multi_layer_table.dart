import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../models/hoist_models.dart';
import '../theme/app_theme.dart';

class MultiLayerTableCard extends StatefulWidget {
  final HoistCalculationResult result;
  final AppStrings strings;

  const MultiLayerTableCard({
    super.key,
    required this.result,
    required this.strings,
  });

  @override
  State<MultiLayerTableCard> createState() => _MultiLayerTableCardState();
}

class _MultiLayerTableCardState extends State<MultiLayerTableCard> {
  bool _metricPitchAndLine = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final c = widget.result.config;
    final l1 = widget.result.layers[0];
    final l2 = widget.result.layers.length > 1 ? widget.result.layers[1] : l1;
    final kLabel = c.spoolingPattern == SpoolingPattern.lebus ? '√3 (1.73205)' : '2.0';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.table_chart_rounded,
                      color: AppColors.cyan,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.multiLayerTitle,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('in / ft')),
                        ButtonSegment(value: true, label: Text('mm / m')),
                      ],
                      selected: {_metricPitchAndLine},
                      onSelectionChanged: (set) {
                        setState(() => _metricPitchAndLine = set.first);
                      },
                      style: ButtonStyle(
                        visualDensity: VisualDensity.compact,
                        textStyle: WidgetStateProperty.all(
                          const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  s.layerSpeedNote,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor:
                        WidgetStateProperty.all(AppColors.surfaceElevated),
                    dataRowMinHeight: 56,
                    dataRowMaxHeight: 64,
                    columnSpacing: 14,
                    horizontalMargin: 12,
                    border: TableBorder.all(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    columns: [
                      DataColumn(label: _colHeader(s.colLayer)),
                      DataColumn(label: _colHeader(s.colWraps), numeric: true),
                      DataColumn(
                        label: _colHeader(
                          '${s.colPitchDiam} (${_metricPitchAndLine ? 'mm' : 'in'})',
                        ),
                        numeric: true,
                      ),
                      DataColumn(
                        label: _colHeader(
                          '${s.colFastLine} (${_metricPitchAndLine ? 'm' : 'ft'})',
                        ),
                        numeric: true,
                      ),
                      DataColumn(
                        label: _colHeader('${s.colBlockRise} (ft / in / cm)'),
                        numeric: true,
                      ),
                      DataColumn(
                        label: _colHeader(
                          '${s.colFullLayerRise} (${_metricPitchAndLine ? 'm' : 'ft'})',
                        ),
                        numeric: true,
                      ),
                      DataColumn(
                        label: _colHeader(s.colSpeedGain),
                        numeric: true,
                      ),
                    ],
                    rows: widget.result.layers.map((layer) {
                      final isFirst = layer.layerNumber == 1;
                      final pitchStr = _metricPitchAndLine
                          ? layer.pitchDiameterMm.toStringAsFixed(1)
                          : layer.pitchDiameterInches.toStringAsFixed(2);
                      final fastLineStr = _metricPitchAndLine
                          ? layer.fastLineMetersPerWrap.toStringAsFixed(3)
                          : layer.fastLineFeetPerWrap.toStringAsFixed(3);
                      final fullLayerStr = _metricPitchAndLine
                          ? '${layer.fullLayerRiseMeters.toStringAsFixed(2)} m'
                          : '${layer.fullLayerRiseFeet.toStringAsFixed(2)} ft';

                      return DataRow(
                        color: WidgetStateProperty.all(
                          isFirst
                              ? AppColors.cyan.withValues(alpha: 0.08)
                              : Colors.transparent,
                        ),
                        cells: [
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isFirst
                                    ? AppColors.cyan.withValues(alpha: 0.2)
                                    : AppColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'L${layer.layerNumber}',
                                style: AppTheme.monoReadout.copyWith(
                                  fontSize: 13,
                                  color: isFirst
                                      ? AppColors.cyan
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              '${layer.wrapsCapacity}',
                              style: AppTheme.monoReadout.copyWith(
                                fontSize: 13,
                                color: AppColors.amber,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              pitchStr,
                              style: AppTheme.monoReadout.copyWith(fontSize: 13),
                            ),
                          ),
                          DataCell(
                            Text(
                              fastLineStr,
                              style: AppTheme.monoReadout.copyWith(fontSize: 13),
                            ),
                          ),
                          DataCell(
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${layer.blockRiseFeetPerWrap.toStringAsFixed(3)} ft',
                                  style: AppTheme.monoReadout.copyWith(
                                    fontSize: 13.5,
                                    color: AppColors.cyan,
                                  ),
                                ),
                                Text(
                                  '${layer.blockRiseInchesPerWrap.toStringAsFixed(2)}" • ${layer.blockRiseCmPerWrap.toStringAsFixed(1)} cm',
                                  style: AppTheme.monoReadout.copyWith(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DataCell(
                            Text(
                              fullLayerStr,
                              style: AppTheme.monoReadout.copyWith(
                                fontSize: 13,
                                color: AppColors.safeGreen,
                              ),
                            ),
                          ),
                          DataCell(
                            isFirst
                                ? Text(
                                    'BASE',
                                    style: AppTheme.monoReadout.copyWith(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  )
                                : Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          AppColors.amber.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: AppColors.amber
                                            .withValues(alpha: 0.6),
                                      ),
                                    ),
                                    child: Text(
                                      '+${layer.percentIncreaseOverLayer1.toStringAsFixed(1)}%',
                                      style: AppTheme.monoReadout.copyWith(
                                        fontSize: 11.5,
                                        color: AppColors.amber,
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Engineering Formula Verification Card (builds 100% engineer confidence)
        Card(
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            leading: const Icon(
              Icons.verified_user_rounded,
              color: AppColors.safeGreen,
            ),
            title: Text(
              s.formulaProofTitle,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            subtitle: Text(
              s.formulaProofSubtitle,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            children: [
              _FormulaLine(
                'D_bare = C_bare / π',
                '${c.bareDrumCircumferenceFeet.toStringAsFixed(3)} ft × 12 / π = ${c.bareDrumDiameterInches.toStringAsFixed(3)} in',
              ),
              _FormulaLine(
                'D₁ = D_bare + d',
                '${c.bareDrumDiameterInches.toStringAsFixed(3)} + ${c.wireDiameterInches.toStringAsFixed(3)} = ${l1.pitchDiameterInches.toStringAsFixed(3)} in',
              ),
              _FormulaLine(
                'C₁ = π × D₁',
                'π × ${l1.pitchDiameterInches.toStringAsFixed(3)} / 12 = ${l1.fastLineFeetPerWrap.toStringAsFixed(4)} ft/wrap',
              ),
              _FormulaLine(
                'ΔH₁ = C₁ / N',
                '${l1.fastLineFeetPerWrap.toStringAsFixed(4)} / ${c.linesStrung} = ${l1.blockRiseFeetPerWrap.toStringAsFixed(4)} ft (${l1.blockRiseCmPerWrap.toStringAsFixed(2)} cm)',
              ),
              _FormulaLine(
                'D₂ = D₁ + $kLabel × d',
                '${l1.pitchDiameterInches.toStringAsFixed(3)} + $kLabel × ${c.wireDiameterInches.toStringAsFixed(3)} = ${l2.pitchDiameterInches.toStringAsFixed(3)} in → ΔH₂ = ${l2.blockRiseFeetPerWrap.toStringAsFixed(4)} ft',
              ),
              _FormulaLine(
                'Full L1 Travel = W₁ × ΔH₁',
                '${l1.wrapsCapacity} × ${l1.blockRiseFeetPerWrap.toStringAsFixed(4)} = ${l1.fullLayerRiseFeet.toStringAsFixed(2)} ft (${l1.fullLayerRiseMeters.toStringAsFixed(2)} m)',
              ),
              _FormulaLine(
                'D/d Ratio = D_bare / d',
                '${c.bareDrumDiameterInches.toStringAsFixed(3)} / ${c.wireDiameterInches.toStringAsFixed(3)} = ${widget.result.drumToRopeRatio.toStringAsFixed(2)}',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _colHeader(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _FormulaLine extends StatelessWidget {
  final String equation;
  final String computed;

  const _FormulaLine(this.equation, this.computed);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              equation,
              style: AppTheme.monoReadout.copyWith(
                fontSize: 12,
                color: AppColors.amber,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              computed,
              style: AppTheme.monoReadout.copyWith(
                fontSize: 12,
                color: AppColors.cyan,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
