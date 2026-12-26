import 'package:cv_studio/domain/use_cases/ats_analyzer.dart';
import 'package:cv_studio/domain/use_cases/sample_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Sample resume achieves strong ATS score', () {
    final doc = SampleDataFactory.createSampleResume();
    final report = AtsAnalyzer.analyze(doc);

    expect(report.overallScore, greaterThanOrEqualTo(75));
    expect(report.bulletCount, greaterThan(0));
    expect(report.quantifiedBulletCount, greaterThan(0));
  });

  test('Blank resume flags critical gaps', () {
    final doc = SampleDataFactory.createBlankResume();
    final report = AtsAnalyzer.analyze(doc);

    expect(report.overallScore, lessThan(40));
    expect(report.issues.isNotEmpty, isTrue);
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
