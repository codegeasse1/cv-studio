import 'package:flutter/material.dart';
import '../../../../domain/models/resume_models.dart';
import '../../../../domain/models/template_definition.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../studio/view_models/studio_view_model.dart';

class DesignControlsPanel extends StatelessWidget {
  const DesignControlsPanel({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final style = viewModel.activeResume.style;
    final theme = Theme.of(context);

    void update(ResumeStyle next) => viewModel.updateStyle(next);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tune, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Typography & Layout',
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: viewModel.applyCompactOnePagePreset,
                icon: const Icon(Icons.fit_screen_outlined, size: 16),
                label: const Text('Fit 1 Page'),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Accent color swatches
          Text('Accent Color', style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final hex in TemplateCatalog.accentSwatches)
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => update(style.copyWith(accentColorValue: hex)),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Color(hex),
                      shape: BoxShape.circle,
                      border: style.accentColorValue == hex
                          ? Border.all(color: theme.colorScheme.onSurface, width: 2.5)
                          : Border.all(color: Colors.black12),
                    ),
                    child: style.accentColorValue == hex
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : null,
                  ),
                ),
              ActionChip(
                avatar: const Icon(Icons.colorize, size: 14),
                label: const Text('Hex'),
                onPressed: () async {
                  final hexStr = (style.accentColorValue & 0x00FFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();
                  final raw = await showTextPromptDialog(
                    context,
                    title: 'Custom Accent Hex',
                    label: '6-digit hex (e.g. 2563EB)',
                    initialValue: hexStr,
                  );
                  if (raw == null) return;
                  final cleaned = raw.replaceAll('#', '').trim();
                  if (RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(cleaned)) {
                    final value = int.parse('FF$cleaned', radix: 16);
                    update(style.copyWith(accentColorValue: value));
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Font family & paper size & date format
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              SizedBox(
                width: 200,
                child: DropdownButtonFormField<ResumeFontFamily>(
                  value: style.fontFamily,
                  decoration: const InputDecoration(labelText: 'Font (ATS-safe)'),
                  items: [
                    for (final f in ResumeFontFamily.values)
                      DropdownMenuItem(value: f, child: Text(f.label)),
                  ],
                  onChanged: (v) {
                    if (v != null) update(style.copyWith(fontFamily: v));
                  },
                ),
              ),
              SizedBox(
                width: 200,
                child: DropdownButtonFormField<ResumePaperSize>(
                  value: style.paperSize,
                  decoration: const InputDecoration(labelText: 'Paper Size'),
                  items: [
                    for (final p in ResumePaperSize.values)
                      DropdownMenuItem(value: p, child: Text(p.shortLabel)),
                  ],
                  onChanged: (v) {
                    if (v != null) update(style.copyWith(paperSize: v));
                  },
                ),
              ),
              SizedBox(
                width: 200,
                child: DropdownButtonFormField<ResumeDateFormat>(
                  value: style.dateFormat,
                  decoration: const InputDecoration(labelText: 'Date Format'),
                  items: [
                    for (final d in ResumeDateFormat.values)
                      DropdownMenuItem(value: d, child: Text(d.label)),
                  ],
                  onChanged: (v) {
                    if (v != null) update(style.copyWith(dateFormat: v));
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          _SliderRow(
            label: 'Font Size',
            valueLabel: '${style.baseFontSize.toStringAsFixed(1)} pt',
            value: style.baseFontSize.clamp(7.8, 12.0),
            min: 7.8,
            max: 12.0,
            onChanged: (v) => update(style.copyWith(baseFontSize: v)),
          ),
          _SliderRow(
            label: 'Line Height',
            valueLabel: style.lineHeight.toStringAsFixed(2),
            value: style.lineHeight.clamp(1.10, 1.65),
            min: 1.10,
            max: 1.65,
            onChanged: (v) => update(style.copyWith(lineHeight: v)),
          ),
          _SliderRow(
            label: 'Section Spacing',
            valueLabel: '${style.sectionSpacing.round()} pt',
            value: style.sectionSpacing.clamp(5.0, 20.0),
            min: 5,
            max: 20,
            onChanged: (v) => update(style.copyWith(sectionSpacing: v)),
          ),
          _SliderRow(
            label: 'Side Margins',
            valueLabel: '${style.marginHorizontal.round()} pt',
            value: style.marginHorizontal.clamp(18.0, 54.0),
            min: 18,
            max: 54,
            onChanged: (v) => update(style.copyWith(marginHorizontal: v)),
          ),
          _SliderRow(
            label: 'Top/Bottom Margins',
            valueLabel: '${style.marginVertical.round()} pt',
            value: style.marginVertical.clamp(16.0, 52.0),
            min: 16,
            max: 52,
            onChanged: (v) => update(style.copyWith(marginVertical: v)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: const Text('Uppercase Section Headings'),
            value: style.uppercaseHeadings,
            onChanged: (v) => update(style.copyWith(uppercaseHeadings: v)),
          ),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 132,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 56,
          child: Text(
            valueLabel,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
