import 'package:flutter/material.dart';
import '../../../../domain/models/template_definition.dart';
import '../../../core/widgets/app_card.dart';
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
    final isDark = theme.brightness == Brightness.dark;
    final activeId = widget.viewModel.activeResume.style.templateId;
    final filtered = _filter == TemplateCategory.all
        ? TemplateCatalog.all
        : TemplateCatalog.all.where((t) => t.categories.contains(_filter)).toList();

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          // Top swipeable / clickable tab bar: Templates | Customize
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            color: isDark ? const Color(0xFF0E1422) : Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 44,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF172033) : const Color(0xFFEEF2F7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TabBar(
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    labelColor: Colors.white,
                    unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                    labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                    tabs: const [
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.dashboard_outlined, size: 16),
                            SizedBox(width: 6),
                            Text('Templates'),
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.tune, size: 16),
                            SizedBox(width: 6),
                            Text('Customize'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                // TAB 1: Templates gallery
                ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 960),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '15 ATS-Safe Layouts',
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Switch instantly without losing content · swipe right for Customize',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (final cat in TemplateCategory.values)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: ChoiceChip(
                                        visualDensity: VisualDensity.compact,
                                        label: Text(cat.label),
                                        selected: _filter == cat,
                                        onSelected: (_) => setState(() => _filter = cat),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            AppCard(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              radius: 12,
                              child: Row(
                                children: [
                                  Icon(Icons.auto_fix_high_outlined, size: 18, color: theme.colorScheme.primary),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Apply template’s recommended font, color & spacing',
                                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  Switch(
                                    value: _applyRecommendedStyle,
                                    onChanged: (v) => setState(() => _applyRecommendedStyle = v),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final cols = constraints.maxWidth >= 780
                                    ? 3
                                    : (constraints.maxWidth >= 480 ? 2 : 1);
                                return GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: filtered.length,
                                  gridDelegate: cols == 1
                                      ? const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 1,
                                          mainAxisSpacing: 12,
                                          mainAxisExtent: 152,
                                        )
                                      : SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: cols,
                                          crossAxisSpacing: 12,
                                          mainAxisSpacing: 12,
                                          childAspectRatio: 0.68,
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
                                                  width: 96,
                                                  height: 130,
                                                  child: TemplateThumbnail(
                                                    templateId: tpl.id,
                                                    accentColor: accent,
                                                  ),
                                                ),
                                                const SizedBox(width: 14),
                                                Expanded(child: _TemplateMeta(tpl: tpl, selected: selected)),
                                              ],
                                            )
                                          : Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: TemplateThumbnail(
                                                    templateId: tpl.id,
                                                    accentColor: accent,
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
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // TAB 2: Customize (Color, Font, Paper Size, Date Format, Spacing, Margins)
                ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Customize Design',
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Fine-tune colors, fonts, paper size & margins · updates your PDF instantly',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 12),
                            DesignControlsPanel(viewModel: widget.viewModel),
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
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
    final badgeColor = tpl.isTwoColumn ? const Color(0xFF06B6D4) : const Color(0xFF10B981);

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
            if (selected) Icon(Icons.check_circle, size: 18, color: theme.colorScheme.primary),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          tpl.description,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.32,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: badgeColor.withAlpha(28),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            tpl.atsRating,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: badgeColor,
            ),
          ),
        ),
      ],
    );
  }
}
