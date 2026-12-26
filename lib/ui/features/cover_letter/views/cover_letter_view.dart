import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../domain/use_cases/plain_text_exporter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../studio/view_models/studio_view_model.dart';

class CoverLetterView extends StatefulWidget {
  const CoverLetterView({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  State<CoverLetterView> createState() => _CoverLetterViewState();
}

class _CoverLetterViewState extends State<CoverLetterView> {
  bool _generating = false;
  bool _exporting = false;
  late TextEditingController _bodyController;
  late String _lastLetterId;

  @override
  void initState() {
    super.initState();
    final letter = widget.viewModel.activeCoverLetter;
    _lastLetterId = letter.id;
    _bodyController = TextEditingController(text: letter.body);
  }

  @override
  void didUpdateWidget(covariant CoverLetterView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final letter = widget.viewModel.activeCoverLetter;
    if (letter.id != _lastLetterId) {
      _lastLetterId = letter.id;
      _bodyController.text = letter.body;
    }
  }

  @override
  void dispose() {
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _draftWithAi() async {
    if (!widget.viewModel.aiSettings.isConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add your API key in Settings → AI Writer first.')),
      );
      return;
    }
    final letter = widget.viewModel.activeCoverLetter;
    setState(() => _generating = true);
    try {
      final drafted = await widget.viewModel.aiService.draftCoverLetter(
        widget.viewModel.aiSettings,
        doc: widget.viewModel.activeResume,
        companyName: letter.companyName.isEmpty ? 'the company' : letter.companyName,
        roleTitle: widget.viewModel.activeResume.contact.headline.isEmpty
            ? 'the target role'
            : widget.viewModel.activeResume.contact.headline,
        jobDescription: widget.viewModel.jobDescription,
      );
      if (!mounted) return;
      _bodyController.text = drafted;
      widget.viewModel.updateActiveCoverLetter(letter.copyWith(body: drafted));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cover letter body drafted with AI!')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('AI error: $e')));
      }
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  Future<void> _export(Future<void> Function() action, String label) async {
    setState(() => _exporting = true);
    try {
      await action();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$label failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resume = widget.viewModel.activeResume;
    final letter = widget.viewModel.activeCoverLetter;
    final accent = Color(resume.style.accentColorValue);

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 108),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StudioSectionHeader(
                  title: 'Matching Cover Letter',
                  subtitle: 'Synced with "${resume.contact.fullName.isEmpty ? resume.title : resume.contact.fullName}" header, font & accent color',
                  trailing: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: _exporting ? null : () => _export(widget.viewModel.shareCoverLetterPdf, 'PDF'),
                        icon: const Icon(Icons.download_outlined, size: 16),
                        label: const Text('PDF'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: _exporting ? null : () => _export(widget.viewModel.shareCoverLetterDocx, 'DOCX'),
                        icon: const Icon(Icons.description_outlined, size: 16),
                        label: const Text('DOCX'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          final txt = PlainTextExporter.exportCoverLetter(letter, resume.contact);
                          Clipboard.setData(ClipboardData(text: txt));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Copied cover letter text.')),
                          );
                        },
                        icon: const Icon(Icons.copy, size: 16),
                        label: const Text('Copy'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Recipient fields
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final two = constraints.maxWidth >= 500;
                          final w = two ? (constraints.maxWidth - 10) / 2 : constraints.maxWidth;
                          return Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              SizedBox(
                                width: w,
                                child: TextFormField(
                                  key: ValueKey('${letter.id}_title'),
                                  initialValue: letter.title,
                                  decoration: const InputDecoration(labelText: 'Document Title'),
                                  onChanged: (v) => widget.viewModel.updateActiveCoverLetter(letter.copyWith(title: v)),
                                ),
                              ),
                              SizedBox(
                                width: w,
                                child: TextFormField(
                                  key: ValueKey('${letter.id}_date'),
                                  initialValue: letter.date,
                                  decoration: const InputDecoration(labelText: 'Date'),
                                  onChanged: (v) => widget.viewModel.updateActiveCoverLetter(letter.copyWith(date: v)),
                                ),
                              ),
                              SizedBox(
                                width: w,
                                child: TextFormField(
                                  key: ValueKey('${letter.id}_rname'),
                                  initialValue: letter.recipientName,
                                  decoration: const InputDecoration(labelText: 'Recipient Name'),
                                  onChanged: (v) =>
                                      widget.viewModel.updateActiveCoverLetter(letter.copyWith(recipientName: v)),
                                ),
                              ),
                              SizedBox(
                                width: w,
                                child: TextFormField(
                                  key: ValueKey('${letter.id}_rtitle'),
                                  initialValue: letter.recipientTitle,
                                  decoration: const InputDecoration(labelText: 'Recipient Title'),
                                  onChanged: (v) =>
                                      widget.viewModel.updateActiveCoverLetter(letter.copyWith(recipientTitle: v)),
                                ),
                              ),
                              SizedBox(
                                width: w,
                                child: TextFormField(
                                  key: ValueKey('${letter.id}_comp'),
                                  initialValue: letter.companyName,
                                  decoration: const InputDecoration(labelText: 'Company Name'),
                                  onChanged: (v) =>
                                      widget.viewModel.updateActiveCoverLetter(letter.copyWith(companyName: v)),
                                ),
                              ),
                              SizedBox(
                                width: w,
                                child: TextFormField(
                                  key: ValueKey('${letter.id}_addr'),
                                  initialValue: letter.companyAddress,
                                  decoration: const InputDecoration(labelText: 'Company City / Address'),
                                  onChanged: (v) =>
                                      widget.viewModel.updateActiveCoverLetter(letter.copyWith(companyAddress: v)),
                                ),
                              ),
                              SizedBox(
                                width: w,
                                child: TextFormField(
                                  key: ValueKey('${letter.id}_sal'),
                                  initialValue: letter.salutation,
                                  decoration: const InputDecoration(labelText: 'Salutation'),
                                  onChanged: (v) =>
                                      widget.viewModel.updateActiveCoverLetter(letter.copyWith(salutation: v)),
                                ),
                              ),
                              SizedBox(
                                width: w,
                                child: TextFormField(
                                  key: ValueKey('${letter.id}_close'),
                                  initialValue: letter.closing,
                                  decoration: const InputDecoration(labelText: 'Closing'),
                                  onChanged: (v) =>
                                      widget.viewModel.updateActiveCoverLetter(letter.copyWith(closing: v)),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Text('Letter Body', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                          const Spacer(),
                          FilledButton.tonalIcon(
                            onPressed: _generating ? null : _draftWithAi,
                            icon: _generating
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.auto_awesome, size: 16),
                            label: const Text('Tailor with AI'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _bodyController,
                        minLines: 8,
                        maxLines: 18,
                        decoration: const InputDecoration(
                          hintText: 'Write 3 concise paragraphs tying your top achievements to this company and role.',
                        ),
                        onChanged: (v) => widget.viewModel.updateActiveCoverLetter(letter.copyWith(body: v)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Live miniature styled sheet preview
                Text('Live Preview', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(32),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: DefaultTextStyle(
                    style: const TextStyle(color: Color(0xFF111827), fontSize: 13, height: 1.48),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          resume.contact.visibleFullName.isEmpty
                              ? (resume.contact.isVisible('fullName') ? 'Your Name' : '')
                              : resume.contact.visibleFullName,
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: accent),
                        ),
                        if (resume.contact.visibleHeadline.isNotEmpty)
                          Text(resume.contact.visibleHeadline, style: const TextStyle(fontWeight: FontWeight.w600)),
                        if (resume.contact.contactLineItems.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              resume.contact.contactLineItems.join('  |  '),
                              style: const TextStyle(fontSize: 11.5, color: Color(0xFF4B5563)),
                            ),
                          ),
                        const SizedBox(height: 8),
                        Container(height: 1.8, color: accent),
                        const SizedBox(height: 18),
                        if (letter.date.isNotEmpty) ...[
                          Text(letter.date, style: const TextStyle(color: Color(0xFF4B5563))),
                          const SizedBox(height: 12),
                        ],
                        for (final line in [
                          letter.recipientName,
                          letter.recipientTitle,
                          letter.companyName,
                          letter.companyAddress,
                        ])
                          if (line.trim().isNotEmpty) Text(line),
                        const SizedBox(height: 14),
                        Text(letter.salutation, style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        Text(letter.body.isEmpty ? 'Start typing your letter above...' : letter.body),
                        const SizedBox(height: 14),
                        Text(letter.closing),
                        const SizedBox(height: 16),
                        Text(
                          resume.contact.visibleFullName.isEmpty
                              ? (resume.contact.isVisible('fullName') ? 'Your Name' : '')
                              : resume.contact.visibleFullName,
                          style: TextStyle(fontWeight: FontWeight.w700, color: accent),
                        ),
                      ],
                    ),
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
