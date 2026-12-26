import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../domain/models/ats_models.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../studio/view_models/studio_view_model.dart';

class AtsCheckerView extends StatefulWidget {
  const AtsCheckerView({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  State<AtsCheckerView> createState() => _AtsCheckerViewState();
}

class _AtsCheckerViewState extends State<AtsCheckerView> {
  late final TextEditingController _jdController;

  @override
  void initState() {
    super.initState();
    _jdController = TextEditingController(text: widget.viewModel.jobDescription);
  }

  @override
  void dispose() {
    _jdController.dispose();
    super.dispose();
  }

  Color _scoreColor(int score) {
    if (score >= 82) return const Color(0xFF047857);
    if (score >= 62) return const Color(0xFFB45309);
    return const Color(0xFFDC2626);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final report = widget.viewModel.atsReport;
    final jd = widget.viewModel.jdMatch;
    final scoreColor = _scoreColor(report.overallScore);

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 108),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const StudioSectionHeader(
                  title: 'ATS Health Checker & JD Matcher',
                  subtitle: 'Instant offline audit of structure, impact metrics, readability & keyword match',
                ),
                const SizedBox(height: 14),

                // Overall Score Card (responsive for narrow phones)
                AppCard(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final gauge = SizedBox(
                        width: 88,
                        height: 88,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: report.overallScore / 100,
                              strokeWidth: 8,
                              backgroundColor: scoreColor.withAlpha(32),
                              valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                            ),
                            Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${report.overallScore}',
                                    style: theme.textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: scoreColor,
                                    ),
                                  ),
                                  Text(
                                    '/100',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );

                      final details = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            report.gradeLabel,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: scoreColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${report.wordCount} words  ·  ${report.bulletCount} bullets  ·  ${report.quantifiedBulletCount} quantified',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 10),
                          for (final cat in report.categories)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 78,
                                    child: Text(cat.name, style: theme.textTheme.labelSmall),
                                  ),
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: LinearProgressIndicator(
                                        value: cat.ratio,
                                        minHeight: 7,
                                        backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    width: 40,
                                    child: Text(
                                      '${cat.score}/${cat.maxScore}',
                                      textAlign: TextAlign.right,
                                      style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      );

                      if (constraints.maxWidth < 360) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(child: gauge),
                            const SizedBox(height: 14),
                            details,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          gauge,
                          const SizedBox(width: 18),
                          Expanded(child: details),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),

                // Job Description Keyword Matcher
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.compare_arrows, color: theme.colorScheme.primary, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Job Description Keyword Matcher',
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const Spacer(),
                          if (jd.totalExtracted > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: _scoreColor(jd.matchPercent).withAlpha(28),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${jd.matchPercent}% Match',
                                style: TextStyle(
                                  color: _scoreColor(jd.matchPercent),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _jdController,
                        minLines: 4,
                        maxLines: 8,
                        decoration: const InputDecoration(
                          hintText: 'Paste a job description here to compare required skills & keywords against your active resume...',
                        ),
                        onChanged: widget.viewModel.setJobDescription,
                      ),
                      if (jd.totalExtracted > 0) ...[
                        const SizedBox(height: 14),
                        if (jd.missingKeywords.isNotEmpty) ...[
                          Row(
                            children: [
                              Text(
                                'Missing Keywords (${jd.missingKeywords.length})',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFB45309),
                                ),
                              ),
                              const Spacer(),
                              TextButton.icon(
                                onPressed: () {
                                  Clipboard.setData(ClipboardData(text: jd.missingKeywords.join(', ')));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Copied missing keywords.')),
                                  );
                                },
                                icon: const Icon(Icons.copy, size: 14),
                                label: const Text('Copy all'),
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final kw in jd.missingKeywords)
                                Chip(
                                  label: Text(kw, style: const TextStyle(fontSize: 12)),
                                  backgroundColor: const Color(0xFFF59E0B).withAlpha(28),
                                  side: BorderSide(color: const Color(0xFFF59E0B).withAlpha(90)),
                                  visualDensity: VisualDensity.compact,
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (jd.matchedKeywords.isNotEmpty) ...[
                          Text(
                            'Matched Keywords (${jd.matchedKeywords.length})',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF047857),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final kw in jd.matchedKeywords)
                                Chip(
                                  label: Text(kw, style: const TextStyle(fontSize: 12)),
                                  backgroundColor: const Color(0xFF10B981).withAlpha(28),
                                  side: BorderSide(color: const Color(0xFF10B981).withAlpha(90)),
                                  visualDensity: VisualDensity.compact,
                                ),
                            ],
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Audit Findings
                Text(
                  'Actionable Findings (${report.issues.length})',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                for (final issue in report.issues)
                  AppCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          issue.severity == AtsSeverity.pass
                              ? Icons.check_circle_outline
                              : (issue.severity == AtsSeverity.warning
                                  ? Icons.warning_amber_rounded
                                  : Icons.error_outline),
                          size: 20,
                          color: issue.severity == AtsSeverity.pass
                              ? const Color(0xFF047857)
                              : (issue.severity == AtsSeverity.warning
                                  ? const Color(0xFFB45309)
                                  : theme.colorScheme.error),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      issue.title,
                                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  Text(
                                    issue.category,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                issue.detail,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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
