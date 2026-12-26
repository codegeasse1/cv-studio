import 'package:flutter/material.dart';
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
      padding: const EdgeInsets.all(16),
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
                        icon: const Icon(Icons.file_upload_outlined, size: 18),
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
                        : (constraints.maxWidth >= 500 ? 2 : 1);
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: resumes.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: 168,
                      ),
                      itemBuilder: (context, idx) {
                        final doc = resumes[idx];
                        final isActive = doc.id == viewModel.activeResume.id;
                        final tpl = TemplateCatalog.byId(doc.style.templateId);
                        final ats = AtsAnalyzer.analyze(doc);

                        return AppCard(
                          borderColor: isActive
                              ? theme.colorScheme.primary
                              : null,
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
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: Color(doc.style.accentColorValue),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      doc.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    padding: EdgeInsets.zero,
                                    iconSize: 18,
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
                                style: theme.textTheme.bodyMedium,
                              ),
                              Text(
                                tpl.name,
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
                                        ? const Color(0xFF047857)
                                        : (ats.overallScore >= 60
                                            ? const Color(0xFFB45309)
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
                const SizedBox(height: 20),
                AppCard(
                  child: Row(
                    children: [
                      Icon(Icons.backup_outlined, color: theme.colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Full Workspace Backup',
                              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              'Export all resumes and cover letters into one JSON file you can restore anytime.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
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
                        child: const Text('Backup'),
                      ),
                    ],
                  ),
                ),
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
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Create New Resume', style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.auto_awesome_outlined),
                title: const Text('Start from Sample Resume'),
                subtitle: const Text('Pre-filled with ATS-friendly wording you can edit quickly'),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await viewModel.createResume(fromSample: true, title: 'Tailored Resume');
                  onOpenEditor();
                },
              ),
              ListTile(
                leading: const Icon(Icons.note_add_outlined),
                title: const Text('Start from Blank'),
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
