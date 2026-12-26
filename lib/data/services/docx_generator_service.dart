import 'dart:convert';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import '../../domain/models/cover_letter_model.dart';
import '../../domain/models/resume_models.dart';
import '../../domain/use_cases/date_formatter.dart';

/// Pure-Dart OOXML (.docx) generator so Word export works 100% offline
/// on Android, Web, and Desktop with clean ATS-friendly Word styling.
class DocxGeneratorService {
  static String _xmlEscape(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  static String _hexColor(int argb) {
    return (argb & 0x00FFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();
  }

  static String _fontName(ResumeFontFamily family) => family.docxFontName;
  static String _headingFontName(ResumeFontFamily family) => family.docxHeadingFontName;

  String _p({
    required String text,
    String font = 'Calibri',
    int halfPt = 20, // 10pt
    bool bold = false,
    bool italic = false,
    String color = '111827',
    int spaceBefore = 0,
    int spaceAfter = 60,
    String? align,
    String? bottomBorderColor,
    int borderSz = 8,
  }) {
    final pPr = StringBuffer('<w:pPr>');
    if (align != null) pPr.write('<w:jc w:val="$align"/>');
    if (bottomBorderColor != null) {
      pPr.write(
        '<w:pBdr><w:bottom w:val="single" w:sz="$borderSz" w:space="2" w:color="$bottomBorderColor"/></w:pBdr>',
      );
    }
    pPr.write('<w:spacing w:before="$spaceBefore" w:after="$spaceAfter" w:line="264" w:lineRule="auto"/>');
    pPr.write('</w:pPr>');

    final rPr = StringBuffer('<w:rPr>');
    rPr.write('<w:rFonts w:ascii="$font" w:hAnsi="$font" w:cs="$font"/>');
    if (bold) rPr.write('<w:b/>');
    if (italic) rPr.write('<w:i/>');
    rPr.write('<w:color w:val="$color"/>');
    rPr.write('<w:sz w:val="$halfPt"/><w:szCs w:val="$halfPt"/>');
    rPr.write('</w:rPr>');

    return '<w:p>$pPr<w:r>$rPr<w:t xml:space="preserve">${_xmlEscape(text)}</w:t></w:r></w:p>';
  }

  String _entryRow({
    required String left,
    required String right,
    required String font,
    required int halfPt,
    bool bold = false,
    bool italic = false,
    String leftColor = '111827',
    String rightColor = '4B5563',
    int spaceBefore = 40,
    int spaceAfter = 20,
  }) {
    final rightTab = 9360; // ~6.5 inches usable width in twips
    final rPrLeft = '<w:rPr><w:rFonts w:ascii="$font" w:hAnsi="$font"/>'
        '${bold ? '<w:b/>' : ''}${italic ? '<w:i/>' : ''}'
        '<w:color w:val="$leftColor"/><w:sz w:val="$halfPt"/><w:szCs w:val="$halfPt"/></w:rPr>';
    final rPrRight = '<w:rPr><w:rFonts w:ascii="$font" w:hAnsi="$font"/>'
        '<w:b/><w:color w:val="$rightColor"/><w:sz w:val="${(halfPt - 2).clamp(16, 24)}"/><w:szCs w:val="${(halfPt - 2).clamp(16, 24)}"/></w:rPr>';

    return '<w:p><w:pPr><w:tabs><w:tab w:val="right" w:pos="$rightTab"/></w:tabs>'
        '<w:spacing w:before="$spaceBefore" w:after="$spaceAfter"/></w:pPr>'
        '<w:r>$rPrLeft<w:t xml:space="preserve">${_xmlEscape(left)}</w:t></w:r>'
        '${right.trim().isNotEmpty ? '<w:r>$rPrRight<w:tab/><w:t xml:space="preserve">${_xmlEscape(right)}</w:t></w:r>' : ''}'
        '</w:p>';
  }

  String _bullet(String text, String font, int halfPt, {bool bold = false, String color = '111827'}) {
    return _p(
      text: '•  ${text.trim()}',
      font: font,
      halfPt: halfPt,
      bold: bold,
      color: color,
      spaceBefore: 0,
      spaceAfter: 30,
    );
  }

  Uint8List _packDocx(String bodyXml, {required bool isLetter}) {
    final pageW = isLetter ? 12240 : 11906;
    final pageH = isLetter ? 15840 : 16838;

    final documentXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        '<w:body>'
        '$bodyXml'
        '<w:sectPr>'
        '<w:pgSz w:w="$pageW" w:h="$pageH"/>'
        '<w:pgMar w:top="720" w:right="790" w:bottom="720" w:left="790" w:header="360" w:footer="360"/>'
        '</w:sectPr>'
        '</w:body></w:document>';

    const contentTypesXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
        '<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>'
        '</Types>';

    const relsXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
        '</Relationships>';

    const docRelsXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
        '</Relationships>';

    const stylesXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        '<w:style w:type="paragraph" w:default="1" w:styleId="Normal">'
        '<w:name w:val="Normal"/></w:style></w:styles>';

    final archive = Archive();
    void addFile(String name, String content) {
      final bytes = utf8.encode(content);
      archive.addFile(ArchiveFile(name, bytes.length, bytes));
    }

    addFile('[Content_Types].xml', contentTypesXml);
    addFile('_rels/.rels', relsXml);
    addFile('word/_rels/document.xml.rels', docRelsXml);
    addFile('word/styles.xml', stylesXml);
    addFile('word/document.xml', documentXml);

    final encoded = ZipEncoder().encode(archive);
    return Uint8List.fromList(encoded ?? const []);
  }

  Future<Uint8List> generateResumeDocx(ResumeDocument doc) async {
    final buf = StringBuffer();
    final font = _fontName(doc.style.fontFamily);
    final headingFont = _headingFontName(doc.style.fontFamily);
    final accent = _hexColor(doc.style.accentColorValue);
    final nameColor = doc.style.nameColorValue != null ? _hexColor(doc.style.nameColorValue!) : accent;
    final headingColor = doc.style.headingColorValue != null ? _hexColor(doc.style.headingColorValue!) : accent;
    final subColor = doc.style.subheadingColorValue != null ? _hexColor(doc.style.subheadingColorValue!) : '111827';
    final bodyColor = doc.style.bodyColorValue != null ? _hexColor(doc.style.bodyColorValue!) : '111827';
    final bodyHalfPt = (doc.style.baseFontSize * 2).round().clamp(16, 24);
    final headingHalfPt = ((doc.style.baseFontSize + doc.style.headingSizeOffset) * 2).round().clamp(16, 36);
    final subHalfPt = ((doc.style.baseFontSize + doc.style.subheadingSizeOffset) * 2).round().clamp(15, 32);
    final borderSz = (doc.style.dividerThickness * 8).round().clamp(2, 20);
    final df = doc.style.dateFormat;

    // Header
    final name = doc.contact.visibleFullName.trim().isEmpty
        ? (doc.contact.isVisible('fullName') ? 'Your Name' : '')
        : doc.contact.visibleFullName.trim();
    if (name.isNotEmpty) {
      buf.write(_p(text: name, font: headingFont, halfPt: 40, bold: true, color: nameColor, spaceAfter: 30));
    }
    if (doc.contact.visibleHeadline.trim().isNotEmpty) {
      buf.write(_p(
        text: doc.contact.visibleHeadline.trim(),
        font: font,
        halfPt: bodyHalfPt + 4,
        bold: doc.style.effectiveBoldSubheadings,
        color: subColor,
        spaceAfter: 40,
      ));
    }
    final contacts = doc.contact.contactLineItems;
    if (contacts.isNotEmpty) {
      buf.write(_p(
        text: contacts.join('  |  '),
        font: font,
        halfPt: bodyHalfPt - 2,
        color: '4B5563',
        spaceAfter: 120,
        bottomBorderColor: doc.style.effectiveShowDividers ? accent : null,
        borderSz: borderSz,
      ));
    }

    void heading(String raw) {
      final label = doc.style.effectiveUppercaseHeadings ? raw.toUpperCase() : raw;
      buf.write(_p(
        text: label,
        font: headingFont,
        halfPt: headingHalfPt,
        bold: doc.style.effectiveBoldHeadings,
        color: headingColor,
        spaceBefore: 160,
        spaceAfter: 60,
        bottomBorderColor: doc.style.effectiveShowDividers ? accent : null,
        borderSz: borderSz,
      ));
    }

    for (final meta in doc.sectionOrder) {
      if (!meta.visible) continue;
      switch (meta.type) {
        case SectionType.summary:
          if (doc.summary.trim().isEmpty) break;
          heading(meta.title);
          buf.write(_p(text: doc.summary.trim(), font: font, halfPt: bodyHalfPt, bold: doc.style.effectiveBoldBodyText, color: bodyColor, spaceAfter: 80));
          break;

        case SectionType.experience:
          if (doc.experience.isEmpty) break;
          heading(meta.title);
          for (final e in doc.experience) {
            final role = e.isVisible('role') ? e.role : '';
            final company = e.isVisible('company') ? e.company : '';
            final loc = e.isVisible('location') ? e.location : '';
            final range = e.isVisible('date')
                ? DateFormatter.formatRange(e.startDate, e.endDate, df, isCurrent: e.isCurrent)
                : '';
            if (role.isNotEmpty || range.isNotEmpty) {
              buf.write(_entryRow(left: role, right: range, font: font, halfPt: subHalfPt, bold: doc.style.effectiveBoldSubheadings, leftColor: subColor));
            }
            if (company.isNotEmpty || loc.isNotEmpty) {
              buf.write(_entryRow(
                left: company,
                right: loc,
                font: font,
                halfPt: bodyHalfPt,
                italic: doc.style.effectiveItalicSubheadings,
                leftColor: '4B5563',
                spaceBefore: 0,
                spaceAfter: 30,
              ));
            }
            if (e.isVisible('bullets')) {
              for (final b in e.bullets.where((b) => b.trim().isNotEmpty)) {
                buf.write(_bullet(b, font, bodyHalfPt, bold: doc.style.effectiveBoldBodyText, color: bodyColor));
              }
            }
          }
          break;

        case SectionType.education:
          if (doc.education.isEmpty) break;
          heading(meta.title);
          for (final ed in doc.education) {
            final inst = ed.isVisible('institution') ? ed.institution : '';
            final range = ed.isVisible('date') ? DateFormatter.formatRange(ed.startDate, ed.endDate, df) : '';
            final deg = ed.isVisible('degree')
                ? [ed.degree, ed.field].where((s) => s.trim().isNotEmpty).join(' in ')
                : '';
            final loc = ed.isVisible('location') ? ed.location : '';
            final showGpa = ed.isVisible('gpa') && ed.gpa.trim().isNotEmpty;
            if (inst.isNotEmpty || range.isNotEmpty) {
              buf.write(_entryRow(left: inst, right: range, font: font, halfPt: subHalfPt, bold: doc.style.effectiveBoldSubheadings, leftColor: subColor));
            }
            final leftSub = showGpa
                ? (deg.isNotEmpty ? '$deg  |  GPA: ${ed.gpa.trim()}' : 'GPA: ${ed.gpa.trim()}')
                : deg;
            if (leftSub.isNotEmpty || loc.isNotEmpty) {
              buf.write(_entryRow(
                left: leftSub,
                right: loc,
                font: font,
                halfPt: bodyHalfPt,
                italic: doc.style.effectiveItalicSubheadings,
                leftColor: '4B5563',
                spaceBefore: 0,
                spaceAfter: 30,
              ));
            }
            if (ed.isVisible('highlights')) {
              for (final h in ed.highlights.where((h) => h.trim().isNotEmpty)) {
                buf.write(_bullet(h, font, bodyHalfPt, bold: doc.style.effectiveBoldBodyText, color: bodyColor));
              }
            }
          }
          break;

        case SectionType.skills:
          final groups = doc.skills.where((g) => g.isVisible('items') && g.items.any((s) => s.trim().isNotEmpty)).toList();
          if (groups.isEmpty) break;
          heading(meta.title);
          for (final g in groups) {
            final joined = g.items.where((s) => s.trim().isNotEmpty).join(', ');
            final text = (g.isVisible('category') && g.category.trim().isNotEmpty)
                ? '${g.category.trim()}: $joined'
                : joined;
            buf.write(_p(text: text, font: font, halfPt: bodyHalfPt, bold: doc.style.effectiveBoldBodyText, color: bodyColor, spaceAfter: 40));
          }
          break;

        case SectionType.projects:
          if (doc.projects.isEmpty) break;
          heading(meta.title);
          for (final p in doc.projects) {
            final name = p.isVisible('name') ? p.name : '';
            final range = p.isVisible('date') ? DateFormatter.formatRange(p.startDate, p.endDate, df) : '';
            if (name.isNotEmpty || range.isNotEmpty) {
              buf.write(_entryRow(left: name, right: range, font: font, halfPt: subHalfPt, bold: doc.style.effectiveBoldSubheadings, leftColor: subColor));
            }
            final sub = [
              if (p.isVisible('role')) p.role,
              if (p.isVisible('technologies')) p.technologies,
              if (p.isVisible('link')) p.link,
            ].where((s) => s.trim().isNotEmpty).join(' | ');
            if (sub.isNotEmpty) {
              buf.write(_p(text: sub, font: font, halfPt: bodyHalfPt - 1, italic: true, color: '4B5563', spaceAfter: 25));
            }
            if (p.isVisible('bullets')) {
              for (final b in p.bullets.where((b) => b.trim().isNotEmpty)) {
                buf.write(_bullet(b, font, bodyHalfPt, bold: doc.style.effectiveBoldBodyText, color: bodyColor));
              }
            }
          }
          break;

        case SectionType.certifications:
          if (doc.certifications.isEmpty) break;
          heading(meta.title);
          for (final c in doc.certifications) {
            final left = [
              if (c.isVisible('name')) c.name,
              if (c.isVisible('issuer') && c.issuer.trim().isNotEmpty) c.issuer.trim(),
              if (c.isVisible('credentialId') && c.credentialId.trim().isNotEmpty) 'ID: ${c.credentialId.trim()}',
            ].where((s) => s.trim().isNotEmpty).join(' — ');
            final right = c.isVisible('date') ? DateFormatter.format(c.date, df) : '';
            if (left.isNotEmpty || right.isNotEmpty) {
              buf.write(_entryRow(left: left, right: right, font: font, halfPt: bodyHalfPt));
            }
          }
          break;

        case SectionType.awards:
          if (doc.awards.isEmpty) break;
          heading(meta.title);
          for (final a in doc.awards) {
            final left = [
              if (a.isVisible('title')) a.title,
              if (a.isVisible('issuer')) a.issuer,
            ].where((s) => s.trim().isNotEmpty).join(' — ');
            final right = a.isVisible('date') ? DateFormatter.format(a.date, df) : '';
            if (left.isNotEmpty || right.isNotEmpty) {
              buf.write(_entryRow(left: left, right: right, font: font, halfPt: bodyHalfPt, bold: true));
            }
            if (a.isVisible('description') && a.description.trim().isNotEmpty) {
              buf.write(_p(text: a.description.trim(), font: font, halfPt: bodyHalfPt, bold: doc.style.effectiveBoldBodyText, color: bodyColor, spaceAfter: 40));
            }
          }
          break;

        case SectionType.languages:
          final items = doc.languages.where((l) => l.name.trim().isNotEmpty).toList();
          if (items.isEmpty) break;
          heading(meta.title);
          buf.write(_p(
            text: items
                .map((l) => (l.isVisible('proficiency') && l.proficiency.trim().isNotEmpty)
                    ? '${l.name.trim()} (${l.proficiency.trim()})'
                    : l.name.trim())
                .join('  •  '),
            font: font,
            halfPt: bodyHalfPt,
          ));
          break;

        case SectionType.publications:
          if (doc.publications.isEmpty) break;
          heading(meta.title);
          for (final pub in doc.publications) {
            final left = [
              if (pub.isVisible('title')) pub.title,
              if (pub.isVisible('publisher')) pub.publisher,
            ].where((s) => s.trim().isNotEmpty).join(' — ');
            final right = pub.isVisible('date') ? DateFormatter.format(pub.date, df) : '';
            if (left.isNotEmpty || right.isNotEmpty) {
              buf.write(_entryRow(left: left, right: right, font: font, halfPt: bodyHalfPt, bold: true));
            }
            if (pub.isVisible('summary') && pub.summary.trim().isNotEmpty) {
              buf.write(_p(text: pub.summary.trim(), font: font, halfPt: bodyHalfPt, bold: doc.style.effectiveBoldBodyText, color: bodyColor, spaceAfter: 40));
            }
          }
          break;

        case SectionType.volunteer:
          if (doc.volunteer.isEmpty) break;
          heading(meta.title);
          for (final v in doc.volunteer) {
            final role = v.isVisible('role') ? v.role : '';
            final org = v.isVisible('organization') ? v.organization : '';
            final loc = v.isVisible('location') ? v.location : '';
            final range = v.isVisible('date') ? DateFormatter.formatRange(v.startDate, v.endDate, df) : '';
            if (role.isNotEmpty || range.isNotEmpty) {
              buf.write(_entryRow(left: role, right: range, font: font, halfPt: subHalfPt, bold: doc.style.effectiveBoldSubheadings, leftColor: subColor));
            }
            if (org.isNotEmpty || loc.isNotEmpty) {
              buf.write(_entryRow(
                left: org,
                right: loc,
                font: font,
                halfPt: bodyHalfPt,
                italic: doc.style.effectiveItalicSubheadings,
                leftColor: '4B5563',
                spaceBefore: 0,
                spaceAfter: 30,
              ));
            }
            if (v.isVisible('bullets')) {
              for (final b in v.bullets.where((b) => b.trim().isNotEmpty)) {
                buf.write(_bullet(b, font, bodyHalfPt, bold: doc.style.effectiveBoldBodyText, color: bodyColor));
              }
            }
          }
          break;

        case SectionType.custom:
          final cs = doc.findCustomSection(meta.id);
          if (cs == null || cs.items.isEmpty) break;
          heading(meta.title);
          for (final it in cs.items) {
            final left = [
              if (it.isVisible('heading')) it.heading,
              if (it.isVisible('subheading')) it.subheading,
            ].where((s) => s.trim().isNotEmpty).join(' — ');
            final right = it.isVisible('date') ? DateFormatter.format(it.date, df) : '';
            if (left.isNotEmpty || right.isNotEmpty) {
              buf.write(_entryRow(left: left, right: right, font: font, halfPt: bodyHalfPt, bold: true));
            }
            if (it.isVisible('bullets')) {
              for (final b in it.bullets.where((b) => b.trim().isNotEmpty)) {
                buf.write(_bullet(b, font, bodyHalfPt, bold: doc.style.effectiveBoldBodyText, color: bodyColor));
              }
            }
          }
          break;
      }
    }

    return _packDocx(buf.toString(), isLetter: doc.style.paperSize == ResumePaperSize.letter);
  }

  Future<Uint8List> generateCoverLetterDocx(CoverLetterDocument letter, ResumeDocument resume) async {
    final buf = StringBuffer();
    final font = _fontName(resume.style.fontFamily);
    final accent = _hexColor(resume.style.accentColorValue);
    final name = resume.contact.fullName.trim().isEmpty ? 'Your Name' : resume.contact.fullName.trim();

    buf.write(_p(text: name, font: font, halfPt: 40, bold: true, color: accent, spaceAfter: 30));
    if (resume.contact.headline.trim().isNotEmpty) {
      buf.write(_p(text: resume.contact.headline.trim(), font: font, halfPt: 22, bold: true, spaceAfter: 40));
    }
    final contacts = resume.contact.contactLineItems;
    if (contacts.isNotEmpty) {
      buf.write(_p(
        text: contacts.join('  |  '),
        font: font,
        halfPt: 18,
        color: '4B5563',
        spaceAfter: 200,
        bottomBorderColor: accent,
      ));
    }
    if (letter.date.trim().isNotEmpty) {
      buf.write(_p(text: letter.date.trim(), font: font, halfPt: 20, color: '4B5563', spaceAfter: 180));
    }
    for (final line in [letter.recipientName, letter.recipientTitle, letter.companyName, letter.companyAddress]) {
      if (line.trim().isNotEmpty) {
        buf.write(_p(text: line.trim(), font: font, halfPt: 20, spaceAfter: 30));
      }
    }
    if (letter.salutation.trim().isNotEmpty) {
      buf.write(_p(text: letter.salutation.trim(), font: font, halfPt: 21, bold: true, spaceBefore: 160, spaceAfter: 120));
    }
    for (final para in letter.body.split(RegExp(r'\n\s*\n'))) {
      if (para.trim().isNotEmpty) {
        buf.write(_p(text: para.trim(), font: font, halfPt: 21, spaceAfter: 140));
      }
    }
    if (letter.closing.trim().isNotEmpty) {
      buf.write(_p(text: letter.closing.trim(), font: font, halfPt: 21, spaceBefore: 140, spaceAfter: 240));
    }
    buf.write(_p(text: name, font: font, halfPt: 22, bold: true, color: accent));

    return _packDocx(buf.toString(), isLetter: resume.style.paperSize == ResumePaperSize.letter);
  }
}
