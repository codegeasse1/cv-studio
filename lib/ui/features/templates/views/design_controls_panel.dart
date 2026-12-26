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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Card 1: Accent Color
        AppCard(
          margin: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.palette_outlined, size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Accent Color',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: viewModel.applyCompactOnePagePreset,
                    icon: const Icon(Icons.fit_screen_outlined, size: 15),
                    label: const Text('Fit 1 Page', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final hex in TemplateCatalog.accentSwatches)
                    InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => update(style.copyWith(accentColorValue: hex)),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Color(hex),
                          shape: BoxShape.circle,
                          border: style.accentColorValue == hex
                              ? Border.all(color: theme.colorScheme.onSurface, width: 2.6)
                              : Border.all(color: Colors.white.withAlpha(50)),
                        ),
                        child: style.accentColorValue == hex
                            ? const Icon(Icons.check, size: 16, color: Colors.white)
                            : null,
                      ),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.colorize, size: 14),
                    label: const Text('Custom Hex'),
                    onPressed: () async {
                      final hexStr = (style.accentColorValue & 0x00FFFFFF)
                          .toRadixString(16)
                          .padLeft(6, '0')
                          .toUpperCase();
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
            ],
          ),
        ),

        // Card 2: Typography & Format
        AppCard(
          margin: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.text_fields_outlined, size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Typography & Page Format',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 460;
                  final w = wide ? (constraints.maxWidth - 10) / 2 : constraints.maxWidth;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      SizedBox(
                        width: constraints.maxWidth,
                        child: DropdownButtonFormField<ResumeFontFamily>(
                          value: style.fontFamily,
                          decoration: const InputDecoration(labelText: 'Font Family (ATS-safe)'),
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
                        width: w,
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
                        width: w,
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
                  );
                },
              ),
              const SizedBox(height: 6),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: const Text('Uppercase Section Headings', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('CLASSIC: WORK EXPERIENCE vs Work Experience'),
                value: style.uppercaseHeadings,
                onChanged: (v) => update(style.copyWith(uppercaseHeadings: v)),
              ),
            ],
          ),
        ),

        // Card 3: Spacing & Margins
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.space_bar_outlined, size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Spacing & Margins',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _SliderTile(
                label: 'Body Font Size',
                valueLabel: '${style.baseFontSize.toStringAsFixed(1)} pt',
                value: style.baseFontSize.clamp(7.8, 12.0),
                min: 7.8,
                max: 12.0,
                onChanged: (v) => update(style.copyWith(baseFontSize: v)),
              ),
              _SliderTile(
                label: 'Line Height',
                valueLabel: style.lineHeight.toStringAsFixed(2),
                value: style.lineHeight.clamp(1.10, 1.65),
                min: 1.10,
                max: 1.65,
                onChanged: (v) => update(style.copyWith(lineHeight: v)),
              ),
              _SliderTile(
                label: 'Section Spacing',
                valueLabel: '${style.sectionSpacing.round()} pt',
                value: style.sectionSpacing.clamp(5.0, 20.0),
                min: 5.0,
                max: 20.0,
                onChanged: (v) => update(style.copyWith(sectionSpacing: v)),
              ),
              _SliderTile(
                label: 'Side Margins',
                valueLabel: '${style.marginHorizontal.round()} pt',
                value: style.marginHorizontal.clamp(18.0, 54.0),
                min: 18.0,
                max: 54.0,
                onChanged: (v) => update(style.copyWith(marginHorizontal: v)),
              ),
              _SliderTile(
                label: 'Top / Bottom Margins',
                valueLabel: '${style.marginVertical.round()} pt',
                value: style.marginVertical.clamp(16.0, 52.0),
                min: 16.0,
                max: 52.0,
                onChanged: (v) => update(style.copyWith(marginVertical: v)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SliderTile extends StatelessWidget {
  const _SliderTile({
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
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        children: [
          Row(
            children: [
              Text(label, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withAlpha(22),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  valueLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
