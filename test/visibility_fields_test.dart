import 'package:cv_studio/domain/models/resume_models.dart';
import 'package:cv_studio/domain/use_cases/plain_text_exporter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Hidden subheading, date, and bullets are omitted from export and preserved in JSON', () {
    final doc = ResumeDocument(
      id: 'vis-1',
      title: 'Visibility Test',
      updatedAt: DateTime.now(),
      contact: const ContactInfo(
        fullName: 'Ada Lovelace',
        headline: 'Hidden Headline',
        email: 'ada@example.com',
        phone: '555-0100',
        hiddenFields: ['headline', 'phone'],
      ),
      customSections: const [
        CustomSection(
          id: 'custom_1',
          title: 'Highlights',
          items: [
            CustomSectionItem(
              id: 'c1',
              heading: 'Main Heading',
              subheading: 'Secret Subheading',
              date: '2025',
              bullets: ['Hidden bullet line'],
              hiddenFields: ['subheading', 'date', 'bullets'],
            ),
          ],
        ),
      ],
      sectionOrder: const [
        ResumeSectionMeta(id: 'custom_1', type: SectionType.custom, title: 'Highlights'),
      ],
    );

    final restored = ResumeDocument.fromJson(doc.toJson());
    final txt = PlainTextExporter.exportResume(restored);

    expect(txt, contains('ADA LOVELACE'));
    expect(txt, contains('ada@example.com'));
    expect(txt, isNot(contains('Hidden Headline')));
    expect(txt, isNot(contains('555-0100')));
    expect(txt, contains('Main Heading'));
    expect(txt, isNot(contains('Secret Subheading')));
    expect(txt, isNot(contains('2025')));
    expect(txt, isNot(contains('Hidden bullet line')));
  });
}
