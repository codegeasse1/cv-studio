import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import '../../../../domain/models/resume_models.dart';
import '../../../../domain/models/template_definition.dart';
import '../../../../domain/use_cases/plain_text_exporter.dart';
import '../../../core/widgets/glass_pill_bar.dart';
import '../../studio/view_models/studio_view_model.dart';

class PreviewView extends StatefulWidget {
  const PreviewView({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  State<PreviewView> createState() => _PreviewViewState();
}

class _PreviewViewState extends State<PreviewView> {
  bool _showAtsText = false;
  bool _busy = false;

  Future<void> _runExport(Future<void> Function() action, String label) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$label failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.viewModel.activeResume;
    final theme = Theme.of(context);
    final tpl = TemplateCatalog.byId(doc.style.templateId);
    final isLetter = doc.style.paperSize == ResumePaperSize.letter;
    final atsText = PlainTextExporter.exportResume(doc);

    return Column(
      children: [
        // Sleek floating glassy switcher + export bar
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
          child: Column(
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: GlassSegmentedTabs(
                    selectedIndex: _showAtsText ? 1 : 0,
                    onChanged: (i) => setState(() => _showAtsText = i == 1),
                    items: const [
                      GlassTabItem(icon: Icons.picture_as_pdf_rounded, label: 'PDF'),
                      GlassTabItem(icon: Icons.text_snippet_rounded, label: 'ATS Text'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${tpl.name} · ${doc.style.paperSize.shortLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      minimumSize: const Size(0, 36),
                    ),
                    onPressed: _busy ? null : () => _runExport(widget.viewModel.shareActivePdf, 'PDF export'),
                    icon: const Icon(Icons.download_outlined, size: 16),
                    label: const Text('PDF'),
                  ),
                  const SizedBox(width: 6),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      minimumSize: const Size(0, 36),
                    ),
                    onPressed: _busy ? null : () => _runExport(widget.viewModel.shareActiveDocx, 'DOCX export'),
                    icon: const Icon(Icons.description_outlined, size: 16),
                    label: const Text('DOCX'),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'More export options',
                    onSelected: (val) {
                      if (val == 'print') _runExport(widget.viewModel.printActivePdf, 'Print');
                      if (val == 'json') _runExport(widget.viewModel.shareActiveJson, 'JSON export');
                      if (val == 'txt') _runExport(widget.viewModel.shareActivePlainText, 'Text export');
                      if (val == 'copy') {
                        Clipboard.setData(ClipboardData(text: atsText));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Copied plain-text ATS parse to clipboard.')),
                        );
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'print', child: Text('Print PDF')),
                      PopupMenuItem(value: 'txt', child: Text('Export Plain Text (.txt)')),
                      PopupMenuItem(value: 'copy', child: Text('Copy ATS Text')),
                      PopupMenuItem(value: 'json', child: Text('Export Resume JSON')),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_busy) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: _showAtsText
              ? _AtsPlainTextPanel(text: atsText)
              : Padding(
                  padding: const EdgeInsets.only(bottom: 84),
                  child: PdfPreview(
                    key: ValueKey('pdf_${doc.id}_${doc.updatedAt.millisecondsSinceEpoch}_${doc.style.templateId}'),
                    useActions: false,
                    allowPrinting: true,
                    allowSharing: true,
                    canChangeOrientation: false,
                    canChangePageFormat: false,
                    canDebug: false,
                    scrollViewDecoration: BoxDecoration(
                      color: theme.scaffoldBackgroundColor,
                    ),
                    initialPageFormat: isLetter ? PdfPageFormat.letter : PdfPageFormat.a4,
                    pdfFileName: '${doc.title}.pdf',
                    build: (format) => widget.viewModel.pdfService.generateResumePdf(doc),
                    loadingWidget: const Center(child: CircularProgressIndicator()),
                  ),
                ),
        ),
      ],
    );
  }
}

class _AtsPlainTextPanel extends StatelessWidget {
  const _AtsPlainTextPanel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 740),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.radar, size: 18, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Exact ATS Reading Order Preview',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: text));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Copied plain text to clipboard.')),
                        );
                      },
                      icon: const Icon(Icons.copy, size: 15),
                      label: const Text('Copy'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'This shows how automated parsers read your resume as plain linear text — with zero hidden tables or image text.',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF0F172A) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: SelectableText(
                    text.isEmpty ? 'Add resume details to inspect the ATS text output.' : text,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12.5,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
