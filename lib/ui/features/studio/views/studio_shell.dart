import 'package:flutter/material.dart';
import '../../ats/views/ats_checker_view.dart';
import '../../cover_letter/views/cover_letter_view.dart';
import '../../editor/views/editor_view.dart';
import '../../preview/views/preview_view.dart';
import '../../settings/views/settings_view.dart';
import '../../templates/views/templates_view.dart';
import '../view_models/studio_view_model.dart';
import 'documents_view.dart';

class StudioShell extends StatefulWidget {
  const StudioShell({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  State<StudioShell> createState() => _StudioShellState();
}

class _StudioShellState extends State<StudioShell> {
  int _selectedIndex = 1; // Start directly in Editor for fast onboarding
  bool _showSplitPreview = true;

  static const _destinations = [
    (icon: Icons.folder_outlined, selectedIcon: Icons.folder, label: 'Resumes'),
    (icon: Icons.edit_note_outlined, selectedIcon: Icons.edit_note, label: 'Edit'),
    (icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard, label: 'Templates'),
    (icon: Icons.picture_as_pdf_outlined, selectedIcon: Icons.picture_as_pdf, label: 'Preview'),
    (icon: Icons.verified_outlined, selectedIcon: Icons.verified, label: 'ATS'),
    (icon: Icons.mail_outline, selectedIcon: Icons.mail, label: 'Letter'),
    (icon: Icons.settings_outlined, selectedIcon: Icons.settings, label: 'Settings'),
  ];

  Widget _buildBody(int index, {required bool isWide}) {
    final vm = widget.viewModel;
    switch (index) {
      case 0:
        return DocumentsView(
          viewModel: vm,
          onOpenEditor: () => setState(() => _selectedIndex = 1),
        );
      case 1:
        if (isWide && _showSplitPreview) {
          return Row(
            children: [
              Expanded(flex: 52, child: EditorView(viewModel: vm)),
              const VerticalDivider(width: 1),
              Expanded(flex: 48, child: PreviewView(viewModel: vm)),
            ],
          );
        }
        return EditorView(viewModel: vm);
      case 2:
        if (isWide && _showSplitPreview) {
          return Row(
            children: [
              Expanded(flex: 54, child: TemplatesView(viewModel: vm)),
              const VerticalDivider(width: 1),
              Expanded(flex: 46, child: PreviewView(viewModel: vm)),
            ],
          );
        }
        return TemplatesView(viewModel: vm);
      case 3:
        return PreviewView(viewModel: vm);
      case 4:
        return AtsCheckerView(viewModel: vm);
      case 5:
        return CoverLetterView(viewModel: vm);
      case 6:
        return SettingsView(viewModel: vm);
      default:
        return EditorView(viewModel: vm);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        if (!vm.initialized) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 980;
            final isTablet = constraints.maxWidth >= 680;
            final atsScore = vm.atsReport.overallScore;
            final canSplit = isDesktop && (_selectedIndex == 1 || _selectedIndex == 2);

            final appBar = AppBar(
              title: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.article_outlined, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 10),
                  const Text('CV Studio', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                  const SizedBox(width: 10),
                  if (vm.isSaving)
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    Text(
                      'Saved',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                ],
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: ActionChip(
                    visualDensity: VisualDensity.compact,
                    avatar: Icon(
                      Icons.verified,
                      size: 15,
                      color: atsScore >= 80
                          ? const Color(0xFF047857)
                          : (atsScore >= 60 ? const Color(0xFFB45309) : const Color(0xFFDC2626)),
                    ),
                    label: Text('ATS $atsScore', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                    onPressed: () => setState(() => _selectedIndex = 4),
                  ),
                ),
                if (canSplit)
                  IconButton(
                    tooltip: _showSplitPreview ? 'Hide split preview' : 'Show split preview',
                    icon: Icon(_showSplitPreview ? Icons.vertical_split : Icons.vertical_split_outlined),
                    onPressed: () => setState(() => _showSplitPreview = !_showSplitPreview),
                  ),
                IconButton(
                  tooltip: 'Toggle Light / Dark',
                  icon: Icon(
                    Theme.of(context).brightness == Brightness.dark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                  ),
                  onPressed: () => vm.setThemeMode(
                    Theme.of(context).brightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark,
                  ),
                ),
                const SizedBox(width: 4),
              ],
            );

            if (isTablet) {
              return Scaffold(
                appBar: appBar,
                body: Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _selectedIndex,
                      labelType: NavigationRailLabelType.all,
                      onDestinationSelected: (i) => setState(() => _selectedIndex = i),
                      destinations: [
                        for (final d in _destinations)
                          NavigationRailDestination(
                            icon: Icon(d.icon),
                            selectedIcon: Icon(d.selectedIcon),
                            label: Text(d.label),
                          ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: _buildBody(_selectedIndex, isWide: isDesktop)),
                  ],
                ),
              );
            }

            // Phone layout with compact scrollable bottom bar covering primary tabs + drawer for extras
            final phoneItems = [0, 1, 2, 3, 4]; // Resumes, Edit, Templates, Preview, ATS
            final navSelected = phoneItems.contains(_selectedIndex) ? phoneItems.indexOf(_selectedIndex) : 0;

            return Scaffold(
              appBar: AppBar(
                title: appBar.title,
                actions: [
                  ...appBar.actions ?? [],
                  IconButton(
                    tooltip: 'Cover Letter',
                    icon: const Icon(Icons.mail_outline),
                    onPressed: () => setState(() => _selectedIndex = 5),
                  ),
                  IconButton(
                    tooltip: 'Settings',
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () => setState(() => _selectedIndex = 6),
                  ),
                ],
              ),
              body: _buildBody(_selectedIndex, isWide: false),
              bottomNavigationBar: NavigationBar(
                selectedIndex: navSelected,
                labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                onDestinationSelected: (idx) => setState(() => _selectedIndex = phoneItems[idx]),
                destinations: [
                  for (final i in phoneItems)
                    NavigationDestination(
                      icon: Icon(_destinations[i].icon),
                      selectedIcon: Icon(_destinations[i].selectedIcon),
                      label: _destinations[i].label,
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
