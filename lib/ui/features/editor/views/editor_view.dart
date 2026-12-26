import 'package:flutter/material.dart';
import '../../../../domain/models/resume_models.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../studio/view_models/studio_view_model.dart';
import 'section_forms.dart';

class EditorView extends StatefulWidget {
  const EditorView({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  State<EditorView> createState() => _EditorViewState();
}

class _EditorViewState extends State<EditorView> {
  final Set<String> _expanded = {'contact', 'summary', 'experience'};
  bool _reorderMode = false;

  IconData _sectionIcon(SectionType type) {
    switch (type) {
      case SectionType.summary:
        return Icons.subject_outlined;
      case SectionType.experience:
        return Icons.work_outline;
      case SectionType.education:
        return Icons.school_outlined;
      case SectionType.skills:
        return Icons.psychology_outlined;
      case SectionType.projects:
        return Icons.code_outlined;
      case SectionType.certifications:
        return Icons.verified_outlined;
      case SectionType.awards:
        return Icons.emoji_events_outlined;
      case SectionType.languages:
        return Icons.translate_outlined;
      case SectionType.publications:
        return Icons.menu_book_outlined;
      case SectionType.volunteer:
        return Icons.volunteer_activism_outlined;
      case SectionType.custom:
        return Icons.dashboard_customize_outlined;
    }
  }

  Widget _formFor(ResumeSectionMeta meta) {
    switch (meta.type) {
      case SectionType.summary:
        return SummaryForm(viewModel: widget.viewModel);
      case SectionType.experience:
        return ExperienceForm(viewModel: widget.viewModel);
      case SectionType.education:
        return EducationForm(viewModel: widget.viewModel);
      case SectionType.skills:
        return SkillsForm(viewModel: widget.viewModel);
      case SectionType.projects:
        return ProjectsForm(viewModel: widget.viewModel);
      case SectionType.certifications:
        return CertificationsForm(viewModel: widget.viewModel);
      case SectionType.awards:
        return AwardsForm(viewModel: widget.viewModel);
      case SectionType.languages:
        return LanguagesForm(viewModel: widget.viewModel);
      case SectionType.publications:
        return PublicationsForm(viewModel: widget.viewModel);
      case SectionType.volunteer:
        return VolunteerForm(viewModel: widget.viewModel);
      case SectionType.custom:
        return CustomSectionForm(viewModel: widget.viewModel, sectionId: meta.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.viewModel.activeResume;
    final theme = Theme.of(context);
    final compactIcon = IconButton.styleFrom(
      padding: const EdgeInsets.all(5),
      minimumSize: const Size(32, 32),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 108),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top quick bar
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () async {
                          final next = await showTextPromptDialog(
                            context,
                            title: 'Rename Resume',
                            label: 'Title',
                            initialValue: doc.title,
                          );
                          if (next != null) await widget.viewModel.renameResume(doc.id, next);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  doc.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(Icons.edit_outlined, size: 15, color: theme.colorScheme.onSurfaceVariant),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        minimumSize: const Size(0, 34),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => setState(() => _reorderMode = !_reorderMode),
                      icon: Icon(_reorderMode ? Icons.check : Icons.swap_vert, size: 16),
                      label: Text(_reorderMode ? 'Done' : 'Reorder', style: const TextStyle(fontSize: 12.5)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10, left: 2),
                  child: Row(
                    children: [
                      Icon(Icons.visibility_outlined, size: 13, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          'Tap any eye icon to hide or show a section or individual field (heading, subheading, date, bullets) in exports.',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Personal Details (always first)
                AppCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => setState(() {
                          if (_expanded.contains('contact')) {
                            _expanded.remove('contact');
                          } else {
                            _expanded.add('contact');
                          }
                        }),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withAlpha(24),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Icon(Icons.person_outline, size: 18, color: theme.colorScheme.primary),
                              ),
                              const SizedBox(width: 11),
                              const Expanded(
                                child: Text(
                                  'Personal Info & Links',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                                ),
                              ),
                              Icon(
                                _expanded.contains('contact') ? Icons.expand_less : Icons.expand_more,
                                size: 22,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_expanded.contains('contact'))
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 2, 14, 14),
                          child: ContactForm(viewModel: widget.viewModel),
                        ),
                    ],
                  ),
                ),

                if (_reorderMode)
                  AppCard(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Drag handles to reorder sections or flip switches to hide/show.',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 8),
                        ReorderableListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: doc.sectionOrder.length,
                          onReorder: widget.viewModel.reorderSections,
                          itemBuilder: (context, idx) {
                            final meta = doc.sectionOrder[idx];
                            return ListTile(
                              key: ValueKey('reorder_${meta.id}'),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                              leading: Icon(_sectionIcon(meta.type), size: 20),
                              title: Text(
                                meta.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Switch(
                                    value: meta.visible,
                                    onChanged: (_) => widget.viewModel.toggleSectionVisibility(meta.id),
                                  ),
                                  const Icon(Icons.drag_handle),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  )
                else
                  for (final meta in doc.sectionOrder)
                    AppCard(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => setState(() {
                              if (_expanded.contains(meta.id)) {
                                _expanded.remove(meta.id);
                              } else {
                                _expanded.add(meta.id);
                              }
                            }),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(14, 11, 8, 11),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: (meta.visible
                                              ? theme.colorScheme.primary
                                              : theme.colorScheme.onSurfaceVariant)
                                          .withAlpha(22),
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    child: Icon(
                                      _sectionIcon(meta.type),
                                      size: 18,
                                      color: meta.visible
                                          ? theme.colorScheme.primary
                                          : theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Text(
                                      meta.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14.5,
                                        color: meta.visible ? null : theme.colorScheme.onSurfaceVariant,
                                        decoration: meta.visible ? null : TextDecoration.lineThrough,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    style: compactIcon,
                                    tooltip: meta.visible ? 'Hide section' : 'Show section',
                                    icon: Icon(
                                      meta.visible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                      size: 18,
                                      color: meta.visible ? theme.colorScheme.onSurfaceVariant : theme.colorScheme.primary,
                                    ),
                                    onPressed: () => widget.viewModel.toggleSectionVisibility(meta.id),
                                  ),
                                  PopupMenuButton<String>(
                                    padding: EdgeInsets.zero,
                                    iconSize: 19,
                                    tooltip: 'Section options',
                                    onSelected: (action) async {
                                      if (action == 'rename') {
                                        final next = await showTextPromptDialog(
                                          context,
                                          title: 'Rename Section Heading',
                                          label: 'Heading',
                                          initialValue: meta.title,
                                        );
                                        if (next != null) widget.viewModel.renameSection(meta.id, next);
                                      } else if (action == 'delete') {
                                        widget.viewModel.removeCustomSection(meta.id);
                                      }
                                    },
                                    itemBuilder: (_) => [
                                      const PopupMenuItem(value: 'rename', child: Text('Rename heading')),
                                      if (meta.type == SectionType.custom)
                                        const PopupMenuItem(value: 'delete', child: Text('Delete section')),
                                    ],
                                  ),
                                  Icon(
                                    _expanded.contains(meta.id) ? Icons.expand_less : Icons.expand_more,
                                    size: 21,
                                  ),
                                  const SizedBox(width: 4),
                                ],
                              ),
                            ),
                          ),
                          if (_expanded.contains(meta.id))
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 2, 14, 14),
                              child: _formFor(meta),
                            ),
                        ],
                      ),
                    ),

                const SizedBox(height: 8),
                Center(
                  child: FilledButton.tonalIcon(
                    onPressed: () async {
                      final title = await showTextPromptDialog(
                        context,
                        title: 'New Custom Section',
                        label: 'Section Heading (e.g. Open Source, Conferences)',
                        confirmLabel: 'Add Section',
                      );
                      if (title != null) widget.viewModel.addCustomSection(title);
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add Custom Section'),
                  ),
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
