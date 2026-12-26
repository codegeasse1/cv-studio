import 'package:flutter/material.dart';
import '../../../../domain/models/template_definition.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/glass_pill_bar.dart';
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
  int _tabIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectTab(int idx) {
    setState(() => _tabIndex = idx);
    _pageController.animateToPage(
      idx,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeId = widget.viewModel.activeResume.style.templateId;
    final filtered = _filter == TemplateCategory.all
        ? TemplateCatalog.all
        : TemplateCatalog.all.where((t) => t.categories.contains(_filter)).toList();

    return Column(
      children: [
        // Floating rounded glassy capsule switcher (tap OR swipe left/right!)
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: GlassSegmentedTabs(
                selectedIndex: _tabIndex,
                onChanged: _selectTab,
                items: const [
                  GlassTabItem(icon: Icons.grid_view_rounded, label: 'Templates'),
                  GlassTabItem(icon: Icons.tune_rounded, label: 'Customize'),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: PageView(
            controller: _pageController,
            onPageChanged: (idx) => setState(() => _tabIndex = idx),
            children: [
              // PAGE 1: Templates gallery
              ListView(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 104),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AccentBarHeading(
                            title: 'ATS-Safe Layouts',
                            badge: '${filtered.length}',
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Switch instantly with zero data loss · swipe right for Customize',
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
                                      shape: const StadiumBorder(),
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
                            radius: 16,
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
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // PAGE 2: Customize (Colors, 12 ATS Fonts, Default/On/Off Styles, Spacing)
              ListView(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 104),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AccentBarHeading(title: 'Customize Design'),
                          const SizedBox(height: 4),
                          Text(
                            'Fine-tune colors, ATS-friendly fonts, bold/italic styles & margins',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          DesignControlsPanel(viewModel: widget.viewModel),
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
    final badgeColor = tpl.isTwoColumn ? const Color(0xFF38BDF8) : const Color(0xFF10B981);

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
            if (selected) Icon(Icons.check_circle_rounded, size: 18, color: theme.colorScheme.primary),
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
              fontWeight: FontWeight.w800,
              color: badgeColor,
            ),
          ),
        ),
      ],
    );
  }
}
