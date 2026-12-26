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

    return ListView(
      padding: const EdgeInsets.all(14),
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
                      child: Text(
                        doc.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Rename resume',
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      onPressed: () async {
                        final next = await showTextPromptDialog(
                          context,
                          title: 'Rename Resume',
                          label: 'Title',
                          initialValue: doc.title,
                        );
                        if (next != null) await widget.viewModel.renameResume(doc.id, next);
                      },
                    ),
                    TextButton.icon(
                      onPressed: () => setState(() => _reorderMode = !_reorderMode),
                      icon: Icon(_reorderMode ? Icons.check : Icons.swap_vert, size: 18),
                      label: Text(_reorderMode ? 'Done' : 'Reorder'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Personal Details (always first)
                AppCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.person_outline, color: theme.colorScheme.primary),
                        title: const Text('Personal Info & Links', style: TextStyle(fontWeight: FontWeight.w700)),
                        trailing: Icon(
                          _expanded.contains('contact') ? Icons.expand_less : Icons.expand_more,
                        ),
                        onTap: () => setState(() {
                          if (_expanded.contains('contact')) {
                            _expanded.remove('contact');
                          } else {
                            _expanded.add('contact');
                          }
                        }),
                      ),
                      if (_expanded.contains('contact'))
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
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
                          'Drag to reorder resume sections or toggle visibility.',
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
                              leading: Icon(_sectionIcon(meta.type), size: 20),
                              title: Text(meta.title),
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
                          ListTile(
                            leading: Icon(
                              _sectionIcon(meta.type),
                              color: meta.visible
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            title: Text(
                              meta.title,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: meta.visible ? null : theme.colorScheme.onSurfaceVariant,
                                decoration: meta.visible ? null : TextDecoration.lineThrough,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Rename heading',
                                  icon: const Icon(Icons.drive_file_rename_outline, size: 18),
                                  onPressed: () async {
                                    final next = await showTextPromptDialog(
                                      context,
                                      title: 'Rename Section Heading',
                                      label: 'Heading',
                                      initialValue: meta.title,
                                    );
                                    if (next != null) widget.viewModel.renameSection(meta.id, next);
                                  },
                                ),
                                IconButton(
                                  tooltip: meta.visible ? 'Hide section' : 'Show section',
                                  icon: Icon(
                                    meta.visible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                    size: 18,
                                  ),
                                  onPressed: () => widget.viewModel.toggleSectionVisibility(meta.id),
                                ),
                                if (meta.type == SectionType.custom)
                                  IconButton(
                                    tooltip: 'Delete custom section',
                                    icon: Icon(Icons.delete_outline, size: 18, color: theme.colorScheme.error),
                                    onPressed: () => widget.viewModel.removeCustomSection(meta.id),
                                  ),
                                Icon(
                                  _expanded.contains(meta.id) ? Icons.expand_less : Icons.expand_more,
                                ),
                              ],
                            ),
                            onTap: () => setState(() {
                              if (_expanded.contains(meta.id)) {
                                _expanded.remove(meta.id);
                              } else {
                                _expanded.add(meta.id);
                              }
                            }),
                          ),
                          if (_expanded.contains(meta.id))
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                              child: _formFor(meta),
                            ),
                        ],
                      ),
                    ),

                const SizedBox(height: 6),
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
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
