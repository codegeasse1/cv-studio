import 'package:cv_studio/domain/models/resume_models.dart';
import 'package:cv_studio/domain/use_cases/ats_analyzer.dart';
import 'package:cv_studio/domain/use_cases/sample_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Sample resume achieves strong ATS score', () {
    final doc = SampleDataFactory.createSampleResume();
    final report = AtsAnalyzer.analyze(doc);

    expect(report.overallScore, greaterThanOrEqualTo(72));
    expect(report.bulletCount, greaterThan(0));
    expect(report.quantifiedBulletCount, greaterThan(0));
  });

  test('Blank resume flags critical gaps', () {
    final doc = SampleDataFactory.createBlankResume();
    final report = AtsAnalyzer.analyze(doc);

    expect(report.overallScore, lessThan(40));
    expect(report.issues.isNotEmpty, isTrue);
  });

  test('Gibberish & invalid dates sharply drop ATS score (never fake 99%)', () {
    final base = SampleDataFactory.createSampleResume();
    final polluted = base.copyWith(
      awards: const [
        AwardItem(id: 'a1', title: 'hh', issuer: 'yyy', date: 'hhh'),
      ],
      publications: const [
        PublicationItem(id: 'p1', title: 'many', publisher: 'kans', date: '2882', link: 'wiuw', summary: '-#-#-'),
        PublicationItem(id: 'p2', title: 'wuwuwu', publisher: 'suhshs', date: 'ahsh', link: 'ahah', summary: 'ajsj'),
      ],
      sectionOrder: base.sectionOrder
          .map((s) => (s.type == SectionType.awards || s.type == SectionType.publications)
              ? s.copyWith(visible: true)
              : s)
          .toList(),
    );

    final report = AtsAnalyzer.analyze(polluted);
    expect(report.overallScore, lessThanOrEqualTo(45));
    expect(report.issues.any((i) => i.title.contains('Gibberish')), isTrue);
    expect(report.issues.any((i) => i.title.contains('Invalid or unreadable dates')), isTrue);
  });

  test('JD matcher finds matched and missing keywords', () {
    final doc = SampleDataFactory.createSampleResume();
    final match = AtsAnalyzer.matchJobDescription(
      doc,
      'Looking for Flutter, GraphQL, TypeScript, Kubernetes, and Terraform engineer.',
    );

    expect(match.totalExtracted, greaterThan(0));
    expect(match.matchedKeywords, contains('flutter'));
    expect(match.matchedKeywords, contains('graphql'));
    expect(match.missingKeywords, contains('kubernetes'));
    expect(match.missingKeywords, contains('terraform'));
  });
}
