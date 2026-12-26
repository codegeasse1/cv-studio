import 'package:flutter/material.dart';
import '../../../../domain/models/resume_models.dart';
import '../../../../domain/models/template_definition.dart';
import '../../../../domain/use_cases/ats_analyzer.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/section_header.dart';
import '../view_models/studio_view_model.dart';

class DocumentsView extends StatelessWidget {
  const DocumentsView({
    super.key,
    required this.viewModel,
    required this.onOpenEditor,
  });

  final StudioViewModel viewModel;
  final VoidCallback onOpenEditor;

  String _relativeDate(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resumes = viewModel.resumes;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StudioSectionHeader(
                  title: 'Your Resumes',
                  subtitle: '${resumes.length} saved locally on this device · auto-saved',
                  trailing: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _importJson(context),
                        icon: const Icon(Icons.file_upload_outlined, size: 17),
                        label: const Text('Import JSON'),
                      ),
                      FilledButton.icon(
                        onPressed: () => _showCreateMenu(context),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('New Resume'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final crossCount = constraints.maxWidth >= 780
                        ? 3
                        : (constraints.maxWidth >= 520 ? 2 : 1);
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: resumes.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: 158,
                      ),
                      itemBuilder: (context, idx) {
                        final doc = resumes[idx];
                        final isActive = doc.id == viewModel.activeResume.id;
                        final tpl = TemplateCatalog.byId(doc.style.templateId);
                        final ats = AtsAnalyzer.analyze(doc);

                        return AppCard(
                          borderColor: isActive ? theme.colorScheme.primary : null,
                          onTap: () {
                            viewModel.selectResume(doc.id);
                            onOpenEditor();
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 11,
                                    height: 11,
                                    decoration: BoxDecoration(
                                      color: Color(doc.style.accentColorValue),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Text(
                                      doc.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    padding: EdgeInsets.zero,
                                    iconSize: 19,
                                    onSelected: (action) async {
                                      if (action == 'rename') {
                                        final next = await showTextPromptDialog(
                                          context,
                                          title: 'Rename Resume',
                                          label: 'Resume title',
                                          initialValue: doc.title,
                                        );
                                        if (next != null) await viewModel.renameResume(doc.id, next);
                                      } else if (action == 'duplicate') {
                                        await viewModel.duplicateResume(doc.id);
                                      } else if (action == 'delete') {
                                        final ok = await showConfirmDialog(
                                          context,
                                          title: 'Delete resume?',
                                          message: 'Remove "${doc.title}" from this device? This cannot be undone.',
                                          confirmLabel: 'Delete',
                                          destructive: true,
                                        );
                                        if (ok) {
                                          final deleted = await viewModel.deleteResume(doc.id);
                                          if (!deleted && context.mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(content: Text('Keep at least one resume in your library.')),
                                            );
                                          }
                                        }
                                      }
                                    },
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(value: 'rename', child: Text('Rename')),
                                      PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                doc.contact.fullName.isEmpty ? 'No name yet' : doc.contact.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${tpl.name} · ${doc.style.paperSize.shortLabel}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const Spacer(),
                              Row(
                                children: [
                                  _Pill(
                                    label: 'ATS ${ats.overallScore}',
                                    color: ats.overallScore >= 80
                                        ? const Color(0xFF10B981)
                                        : (ats.overallScore >= 60
                                            ? const Color(0xFFF59E0B)
                                            : theme.colorScheme.error),
                                  ),
                                  if (isActive) ...[
                                    const SizedBox(width: 6),
                                    _Pill(label: 'Active', color: theme.colorScheme.primary),
                                  ],
                                  const Spacer(),
                                  Text(
                                    _relativeDate(doc.updatedAt),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 18),
                AppCard(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final info = Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withAlpha(28),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(Icons.backup_outlined, color: theme.colorScheme.primary, size: 21),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Full Workspace Backup',
                                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Export all resumes and cover letters into one JSON file you can restore anytime.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                      final btn = OutlinedButton.icon(
                        onPressed: () async {
                          try {
                            await viewModel.shareWorkspaceBackup();
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Export failed: $e')),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.file_download_outlined, size: 17),
                        label: const Text('Backup'),
                      );
                      if (constraints.maxWidth < 460) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [info, const SizedBox(height: 12), btn],
                        );
                      }
                      return Row(children: [Expanded(child: info), const SizedBox(width: 12), btn]);
                    },
                  ),
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showCreateMenu(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Create New Resume',
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: const Icon(Icons.auto_awesome_outlined),
                title: const Text('Start from Sample Resume', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Pre-filled with ATS-friendly wording you can edit quickly'),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await viewModel.createResume(fromSample: true, title: 'Tailored Resume');
                  onOpenEditor();
                },
              ),
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: const Icon(Icons.note_add_outlined),
                title: const Text('Start from Blank', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Empty sections ready for your own details'),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await viewModel.createResume(fromSample: false, title: 'Blank Resume');
                  onOpenEditor();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _importJson(BuildContext context) async {
    try {
      final raw = await viewModel.exportService.pickJsonFileContent();
      if (raw == null) return;
      final count = await viewModel.importFromJsonString(raw);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Imported $count resume(s) successfully.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import failed: $e')),
        );
      }
    }
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
