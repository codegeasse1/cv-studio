import 'package:flutter/material.dart';
import '../../../../domain/models/resume_models.dart';
import '../../../../domain/models/template_definition.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../studio/view_models/studio_view_model.dart';

class DesignControlsPanel extends StatelessWidget {
  const DesignControlsPanel({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  static const List<int> _textSwatches = [
    0xFF111827, // Rich Black
    0xFF1E293B, // Deep Slate
    0xFF374151, // Charcoal
    0xFF4B5563, // Muted Gray
    0xFF1E3A8A, // Royal Navy
    0xFF2563EB, // Studio Blue
    0xFF0F766E, // Deep Teal
    0xFF047857, // Emerald
    0xFF9F1239, // Burgundy
    0xFF92400E, // Amber Bronze
  ];

  @override
  Widget build(BuildContext context) {
    final style = viewModel.activeResume.style;
    final theme = Theme.of(context);

    void update(ResumeStyle next) => viewModel.updateStyle(next);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Card 1: Colors (Accent, Name, Headings, Subheadings, Body Text)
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
                    'Colors',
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
              _ColorRow(
                label: 'Accent / Dividers / Bullets',
                selectedHex: style.accentColorValue,
                swatches: TemplateCatalog.accentSwatches,
                onPick: (hex) => update(style.copyWith(accentColorValue: hex)),
              ),
              const SizedBox(height: 12),
              _ColorRow(
                label: 'Full Name Color',
                selectedHex: style.nameColorValue,
                swatches: _textSwatches,
                onPick: (hex) => update(style.copyWith(nameColorValue: hex)),
                onReset: style.nameColorValue != null
                    ? () => update(style.copyWith(clearNameColor: true))
                    : null,
              ),
              const SizedBox(height: 12),
              _ColorRow(
                label: 'Section Headings Color',
                selectedHex: style.headingColorValue,
                swatches: _textSwatches,
                onPick: (hex) => update(style.copyWith(headingColorValue: hex)),
                onReset: style.headingColorValue != null
                    ? () => update(style.copyWith(clearHeadingColor: true))
                    : null,
              ),
              const SizedBox(height: 12),
              _ColorRow(
                label: 'Subheadings / Role Titles Color',
                selectedHex: style.subheadingColorValue,
                swatches: _textSwatches,
                onPick: (hex) => update(style.copyWith(subheadingColorValue: hex)),
                onReset: style.subheadingColorValue != null
                    ? () => update(style.copyWith(clearSubheadingColor: true))
                    : null,
              ),
              const SizedBox(height: 12),
              _ColorRow(
                label: 'Body Text / Bullets Color',
                selectedHex: style.bodyColorValue,
                swatches: _textSwatches,
                onPick: (hex) => update(style.copyWith(bodyColorValue: hex)),
                onReset: style.bodyColorValue != null
                    ? () => update(style.copyWith(clearBodyColor: true))
                    : null,
              ),
            ],
          ),
        ),

        // Card 2: ATS-Friendly Fonts & Format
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
                    'ATS-Friendly Fonts & Page Format',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ResumeFontFamily>(
                value: style.fontFamily,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Font Family (All ATS Friendly)'),
                items: [
                  for (final f in ResumeFontFamily.values)
                    DropdownMenuItem(
                      value: f,
                      child: Text(f.label, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) update(style.copyWith(fontFamily: v));
                },
              ),
              const SizedBox(height: 6),
              Text(
                'Every font above is ATS-safe. DOCX exports exact Word font names; offline PDF uses crisp Helvetica / Times / Courier equivalents with matched spacing.',
                style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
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
            ],
          ),
        ),

        // Card 3: Bold, Italic, Case & Divider Styling (with Default / On / Off)
        AppCard(
          margin: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.format_bold, size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Heading, Subheading & Text Styles',
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (style.hasStyleOverrides)
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        minimumSize: const Size(0, 28),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => update(style.resetStylesToDefault()),
                      child: const Text('Reset', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Stays on Default automatically — pick On or Off only when you want to override the template.',
                style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              _TriStyleRow(
                label: 'Section Headings Bold',
                value: style.boldHeadings,
                onLabel: 'Bold',
                offLabel: 'Normal',
                onChanged: (v) => update(v == null
                    ? style.copyWith(clearBoldHeadings: true)
                    : style.copyWith(boldHeadings: v)),
              ),
              _TriStyleRow(
                label: 'Section Headings Case',
                value: style.uppercaseHeadings,
                onLabel: 'UPPER',
                offLabel: 'Normal',
                onChanged: (v) => update(v == null
                    ? style.copyWith(clearUppercaseHeadings: true)
                    : style.copyWith(uppercaseHeadings: v)),
              ),
              _TriStyleRow(
                label: 'Subheadings Bold',
                value: style.boldSubheadings,
                onLabel: 'Bold',
                offLabel: 'Normal',
                onChanged: (v) => update(v == null
                    ? style.copyWith(clearBoldSubheadings: true)
                    : style.copyWith(boldSubheadings: v)),
              ),
              _TriStyleRow(
                label: 'Subtitles Italic',
                value: style.italicSubheadings,
                onLabel: 'Italic',
                offLabel: 'Normal',
                onChanged: (v) => update(v == null
                    ? style.copyWith(clearItalicSubheadings: true)
                    : style.copyWith(italicSubheadings: v)),
              ),
              _TriStyleRow(
                label: 'Body Text / Bullets',
                value: style.boldBodyText,
                onLabel: 'Bold',
                offLabel: 'Normal',
                onChanged: (v) => update(v == null
                    ? style.copyWith(clearBoldBodyText: true)
                    : style.copyWith(boldBodyText: v)),
              ),
              _TriStyleRow(
                label: 'Divider Lines',
                value: style.showDividers,
                onLabel: 'Show',
                offLabel: 'Hide',
                onChanged: (v) => update(v == null
                    ? style.copyWith(clearShowDividers: true)
                    : style.copyWith(showDividers: v)),
              ),
              const SizedBox(height: 8),
              _SliderTile(
                label: 'Heading Size Boost',
                valueLabel: '${style.headingSizeOffset >= 0 ? '+' : ''}${style.headingSizeOffset.toStringAsFixed(1)} pt',
                value: style.headingSizeOffset.clamp(-0.5, 4.0),
                min: -0.5,
                max: 4.0,
                onChanged: (v) => update(style.copyWith(headingSizeOffset: v)),
              ),
              _SliderTile(
                label: 'Subheading Size Boost',
                valueLabel: '${style.subheadingSizeOffset >= 0 ? '+' : ''}${style.subheadingSizeOffset.toStringAsFixed(1)} pt',
                value: style.subheadingSizeOffset.clamp(-0.5, 3.0),
                min: -0.5,
                max: 3.0,
                onChanged: (v) => update(style.copyWith(subheadingSizeOffset: v)),
              ),
              if (style.effectiveShowDividers)
                _SliderTile(
                  label: 'Divider Line Thickness',
                  valueLabel: '${style.dividerThickness.toStringAsFixed(1)} pt',
                  value: style.dividerThickness.clamp(0.3, 2.5),
                  min: 0.3,
                  max: 2.5,
                  onChanged: (v) => update(style.copyWith(dividerThickness: v)),
                ),
            ],
          ),
        ),

        // Card 4: Spacing & Margins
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

class _ColorRow extends StatelessWidget {
  const _ColorRow({
    required this.label,
    required this.selectedHex,
    required this.swatches,
    required this.onPick,
    this.onReset,
  });

  final String label;
  final int? selectedHex;
  final List<int> swatches;
  final ValueChanged<int> onPick;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            if (onReset != null)
              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: onReset,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Text(
                    'Reset',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: theme.colorScheme.primary),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final hex in swatches)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => onPick(hex),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Color(hex),
                        shape: BoxShape.circle,
                        border: selectedHex == hex
                            ? Border.all(color: theme.colorScheme.onSurface, width: 2.5)
                            : Border.all(color: Colors.white.withAlpha(45)),
                      ),
                      child: selectedHex == hex
                          ? const Icon(Icons.check, size: 14, color: Colors.white)
                          : null,
                    ),
                  ),
                ),
              ActionChip(
                visualDensity: VisualDensity.compact,
                avatar: const Icon(Icons.colorize, size: 13),
                label: const Text('Hex', style: TextStyle(fontSize: 11.5)),
                onPressed: () async {
                  final initial = ((selectedHex ?? 0xFF1E3A8A) & 0x00FFFFFF)
                      .toRadixString(16)
                      .padLeft(6, '0')
                      .toUpperCase();
                  final raw = await showTextPromptDialog(
                    context,
                    title: 'Custom Color ($label)',
                    label: '6-digit hex (e.g. 2563EB)',
                    initialValue: initial,
                  );
                  if (raw == null) return;
                  final cleaned = raw.replaceAll('#', '').trim();
                  if (RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(cleaned)) {
                    onPick(int.parse('FF$cleaned', radix: 16));
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TriStyleRow extends StatelessWidget {
  const _TriStyleRow({
    required this.label,
    required this.value,
    required this.onLabel,
    required this.offLabel,
    required this.onChanged,
  });

  final String label;
  final bool? value;
  final String onLabel;
  final String offLabel;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final options = <(bool?, String)>[
      (null, 'Default'),
      (true, onLabel),
      (false, offLabel),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF172033) : const Color(0xFFEEF2F7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                for (final opt in options)
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(7),
                      onTap: () => onChanged(opt.$1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        decoration: BoxDecoration(
                          color: value == opt.$1
                              ? theme.colorScheme.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          opt.$2,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: value == opt.$1
                                ? Colors.white
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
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
