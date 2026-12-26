import 'package:flutter/material.dart';
import '../../../../domain/models/template_definition.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../studio/view_models/studio_view_model.dart';
import 'design_controls_panel.dart';
import 'template_thumbnail.dart';

class TemplatesView extends StatefulWidget {
  const TemplatesView({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  State<TemplatesView> createState() => _TemplatesViewState();
}

class _TemplatesViewState extends State<TemplatesView> {
  TemplateCategory _filter = TemplateCategory.all;
  bool _applyRecommendedStyle = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeId = widget.viewModel.activeResume.style.templateId;
    final filtered = _filter == TemplateCategory.all
        ? TemplateCatalog.all
        : TemplateCatalog.all.where((t) => t.categories.contains(_filter)).toList();

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StudioSectionHeader(
                  title: 'Resume Templates',
                  subtitle: '15 ATS-safe layouts · switch instantly without losing your content',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final cat in TemplateCategory.values)
                      ChoiceChip(
                        label: Text(cat.label),
                        selected: _filter == cat,
                        onSelected: (_) => setState(() => _filter = cat),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Also apply each template’s recommended font, color & spacing'),
                  value: _applyRecommendedStyle,
                  onChanged: (v) => setState(() => _applyRecommendedStyle = v == true),
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 780
                        ? 3
                        : (constraints.maxWidth >= 460 ? 2 : 1);
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filtered.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: cols == 1 ? 1.55 : 0.68,
                      ),
                      itemBuilder: (context, idx) {
                        final tpl = filtered[idx];
                        final selected = tpl.id == activeId;
                        final accent = selected
                            ? Color(widget.viewModel.activeResume.style.accentColorValue)
                            : Color(tpl.defaultAccent);

                        return AppCard(
                          padding: const EdgeInsets.all(10),
                          borderColor: selected ? theme.colorScheme.primary : null,
                          onTap: () => widget.viewModel.applyTemplate(
                            tpl.id,
                            applyDefaults: _applyRecommendedStyle,
                          ),
                          child: cols == 1
                              ? Row(
                                  children: [
                                    SizedBox(
                                      width: 118,
                                      child: TemplateThumbnail(templateId: tpl.id, accentColor: accent),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(child: _TemplateMeta(tpl: tpl, selected: selected)),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Center(
                                        child: TemplateThumbnail(templateId: tpl.id, accentColor: accent),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    _TemplateMeta(tpl: tpl, selected: selected),
                                  ],
                                ),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 18),
                DesignControlsPanel(viewModel: widget.viewModel),
                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TemplateMeta extends StatelessWidget {
  const _TemplateMeta({required this.tpl, required this.selected});
  final TemplateDefinition tpl;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                tpl.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            if (selected)
              Icon(Icons.check_circle, size: 17, color: theme.colorScheme.primary),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          tpl.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: (tpl.isTwoColumn ? const Color(0xFF0E7490) : const Color(0xFF047857)).withAlpha(24),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            tpl.atsRating,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: tpl.isTwoColumn ? const Color(0xFF0E7490) : const Color(0xFF047857),
            ),
          ),
        ),
      ],
    );
  }
}
