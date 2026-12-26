import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:cv_studio/data/services/docx_generator_service.dart';
import 'package:cv_studio/domain/use_cases/sample_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('DocxGeneratorService produces valid OOXML ZIP containing resume text', () async {
    final doc = SampleDataFactory.createSampleResume();
    final bytes = await DocxGeneratorService().generateResumeDocx(doc);

    expect(bytes.isNotEmpty, isTrue);
    final archive = ZipDecoder().decodeBytes(bytes);
    final names = archive.files.map((f) => f.name).toSet();

    expect(names, contains('[Content_Types].xml'));
    expect(names, contains('_rels/.rels'));
    expect(names, contains('word/document.xml'));
    expect(names, contains('word/styles.xml'));

    final docFile = archive.findFile('word/document.xml')!;
    final xml = utf8.decode(docFile.content as List<int>);
    expect(xml, contains('Aarav Mehta'));
    expect(xml, contains('Northstar Labs'));
  });
}
