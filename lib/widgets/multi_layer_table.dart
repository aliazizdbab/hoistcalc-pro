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

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.table_chart_rounded, color: AppColors.cyan, size: 20),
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
                      const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              s.layerSpeedNote,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(AppColors.surfaceElevated),
                dataRowMinHeight: 54,
                dataRowMaxHeight: 62,
                columnSpacing: 16,
                horizontalMargin: 12,
                border: TableBorder.all(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
                columns: [
                  DataColumn(label: _colHeader(s.colLayer)),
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

                  return DataRow(
                    color: WidgetStateProperty.all(
                      isFirst
                          ? AppColors.cyan.withValues(alpha: 0.08)
                          : Colors.transparent,
                    ),
                    cells: [
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                              color: isFirst ? AppColors.cyan : AppColors.textPrimary,
                            ),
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
                                  color: AppColors.amber.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: AppColors.amber.withValues(alpha: 0.6),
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
