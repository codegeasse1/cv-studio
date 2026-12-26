import 'package:cv_studio/domain/models/resume_models.dart';
import 'package:cv_studio/domain/use_cases/plain_text_exporter.dart';
import 'package:cv_studio/domain/use_cases/sample_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PlainTextExporter respects hidden sections and section order', () {
    final sample = SampleDataFactory.createSampleResume();
    final hidden = sample.copyWith(
      sectionOrder: sample.sectionOrder
          .map((s) => s.type == SectionType.projects ? s.copyWith(visible: false) : s)
          .toList(),
    );

    final txt = PlainTextExporter.exportResume(hidden);
    expect(txt, contains('AARAV MEHTA'));
    expect(txt, contains('WORK EXPERIENCE'));
    expect(txt, isNot(contains('ResumeParse CLI')));
  });
}
