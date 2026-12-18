import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../models/hoist_models.dart';
import '../theme/app_theme.dart';

class PresetsManagerView extends StatelessWidget {
  final List<RigPreset> presets;
  final AppStrings strings;
  final ValueChanged<RigPreset> onLoadPreset;
  final ValueChanged<String> onDeletePreset;
  final ValueChanged<String> onSaveCurrentAsPreset;

  const PresetsManagerView({
    super.key,
    required this.presets,
    required this.strings,
    required this.onLoadPreset,
    required this.onDeletePreset,
    required this.onSaveCurrentAsPreset,
  });

  Future<void> _showSaveDialog(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(strings.saveCurrentPreset),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: strings.presetNameHint,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(strings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              final trimmed = controller.text.trim();
              if (trimmed.isNotEmpty) {
                Navigator.of(ctx).pop(trimmed);
              }
            },
            child: Text(strings.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null && name.isNotEmpty) {
      onSaveCurrentAsPreset(name);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          onPressed: () => _showSaveDialog(context),
          icon: const Icon(Icons.bookmark_add_rounded),
          label: Text(strings.saveCurrentPreset),
        ),
        const SizedBox(height: 14),
        if (presets.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  strings.noPresets,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ),
          )
        else
          ...presets.map((preset) {
            final cfg = preset.config;
            final patternStr = cfg.spoolingPattern == SpoolingPattern.lebus
                ? 'Lebus'
                : 'Smooth';
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.oil_barrel_rounded,
                            color: AppColors.amber,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              preset.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => onDeletePreset(preset.id),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.criticalRed,
                            ),
                            tooltip: strings.delete,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _SpecChip(
                            'C: ${cfg.bareDrumCircumferenceFeet.toStringAsFixed(2)} ft',
                          ),
                          _SpecChip(
                            'D: ${cfg.bareDrumDiameterInches.toStringAsFixed(2)}"',
                          ),
                          _SpecChip(
                            'd: ${cfg.wireDiameterInches.toStringAsFixed(3)}"',
                          ),
                          _SpecChip('N: ${cfg.linesStrung}'),
                          _SpecChip(patternStr),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => onLoadPreset(preset),
                          icon: const Icon(Icons.download_rounded, size: 18),
                          label: Text(strings.load),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _SpecChip extends StatelessWidget {
  final String text;
  const _SpecChip(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        text,
        style: AppTheme.monoReadout.copyWith(
          fontSize: 11.5,
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
