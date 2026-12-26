import 'package:cv_studio/domain/models/resume_models.dart';
import 'package:cv_studio/domain/use_cases/sample_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ResumeDocument JSON round-trip preserves all fields', () {
    final original = SampleDataFactory.createSampleResume(title: 'Round Trip');
    final json = original.toJson();
    final restored = ResumeDocument.fromJson(json);

    expect(restored.id, original.id);
    expect(restored.title, 'Round Trip');
    expect(restored.contact.fullName, original.contact.fullName);
    expect(restored.experience.length, original.experience.length);
    expect(restored.education.length, original.education.length);
    expect(restored.skills.length, original.skills.length);
    expect(restored.projects.length, original.projects.length);
    expect(restored.certifications.length, original.certifications.length);
    expect(restored.sectionOrder.length, original.sectionOrder.length);
    expect(restored.style.templateId, original.style.templateId);
    expect(restored.style.accentColorValue, original.style.accentColorValue);
  });
}
