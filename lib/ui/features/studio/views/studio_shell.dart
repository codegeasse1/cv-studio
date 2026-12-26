import 'package:flutter/material.dart';
import '../../../core/widgets/glass_pill_bar.dart';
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

  static const _dockItems = [
    GlassDockItem(icon: Icons.folder_outlined, selectedIcon: Icons.folder_rounded, label: 'Resumes'),
    GlassDockItem(icon: Icons.edit_note_outlined, selectedIcon: Icons.edit_note_rounded, label: 'Edit'),
    GlassDockItem(icon: Icons.grid_view_outlined, selectedIcon: Icons.grid_view_rounded, label: 'Templates'),
    GlassDockItem(icon: Icons.picture_as_pdf_outlined, selectedIcon: Icons.picture_as_pdf_rounded, label: 'Preview'),
    GlassDockItem(icon: Icons.verified_outlined, selectedIcon: Icons.verified_rounded, label: 'ATS'),
    GlassDockItem(icon: Icons.mail_outline_rounded, selectedIcon: Icons.mail_rounded, label: 'Letter'),
    GlassDockItem(icon: Icons.settings_outlined, selectedIcon: Icons.settings_rounded, label: 'Settings'),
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

  Widget _brandMark() {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E3A8A), Color(0xFF4F8BFF)],
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Icon(Icons.description_outlined, color: Colors.white, size: 17),
          Positioned(
            right: 4,
            bottom: 4,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.2),
              ),
            ),
          ),
        ],
      ),
    );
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
            final scoreColor = atsScore >= 80
                ? const Color(0xFF10B981)
                : (atsScore >= 60 ? const Color(0xFFF59E0B) : const Color(0xFFFF6B6B));
            final isDark = Theme.of(context).brightness == Brightness.dark;

            final atsPill = InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => setState(() => _selectedIndex = 4),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: scoreColor.withAlpha(isDark ? 34 : 24),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: scoreColor.withAlpha(110)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.verified_rounded, size: 13, color: scoreColor),
                    const SizedBox(width: 4),
                    Text(
                      'ATS $atsScore',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        color: scoreColor,
                      ),
                    ),
                  ],
                ),
              ),
            );

            final topBar = AppBar(
              titleSpacing: 16,
              title: Row(
                children: [
                  _brandMark(),
                  const SizedBox(width: 10),
                  const Flexible(
                    child: Text(
                      'CV Studio',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17.5, letterSpacing: -0.3),
                    ),
                  ),
                  const SizedBox(width: 7),
                  if (vm.isSaving)
                    const SizedBox(
                      width: 11,
                      height: 11,
                      child: CircularProgressIndicator(strokeWidth: 1.8),
                    )
                  else
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
              actions: [
                atsPill,
                const SizedBox(width: 4),
                if (canSplit)
                  IconButton(
                    tooltip: _showSplitPreview ? 'Hide split preview' : 'Show split preview',
                    icon: Icon(_showSplitPreview ? Icons.vertical_split : Icons.vertical_split_outlined, size: 20),
                    onPressed: () => setState(() => _showSplitPreview = !_showSplitPreview),
                  ),
                IconButton(
                  tooltip: 'Toggle Light / Dark',
                  icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined, size: 20),
                  onPressed: () => vm.setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark),
                ),
                const SizedBox(width: 6),
              ],
            );

            if (isTablet) {
              return Scaffold(
                appBar: topBar,
                body: Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _selectedIndex,
                      backgroundColor: isDark ? const Color(0xFF0A0E16) : Colors.white,
                      labelType: NavigationRailLabelType.all,
                      onDestinationSelected: (i) => setState(() => _selectedIndex = i),
                      destinations: [
                        for (final d in _dockItems)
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

            // Phone layout with floating frosted-glass capsule bottom dock (all 7 tabs!)
            return Scaffold(
              extendBody: true,
              appBar: topBar,
              body: _buildBody(_selectedIndex, isWide: false),
              bottomNavigationBar: GlassBottomDock(
                items: _dockItems,
                selectedIndex: _selectedIndex,
                onSelected: (i) => setState(() => _selectedIndex = i),
              ),
            );
          },
        );
      },
    );
  }
}
