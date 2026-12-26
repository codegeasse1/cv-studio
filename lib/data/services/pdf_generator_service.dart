import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../domain/models/cover_letter_model.dart';
import '../../domain/models/resume_models.dart';
import '../../domain/use_cases/date_formatter.dart';

class _FontBundle {
  final pw.Font regular;
  final pw.Font bold;
  final pw.Font italic;
  final pw.Font boldItalic;

  const _FontBundle({
    required this.regular,
    required this.bold,
    required this.italic,
    required this.boldItalic,
  });

  factory _FontBundle.fromFamily(ResumeFontFamily family) {
    switch (family) {
      case ResumeFontFamily.serif:
      case ResumeFontFamily.georgia:
      case ResumeFontFamily.garamond:
      case ResumeFontFamily.cambria:
        return _FontBundle(
          regular: pw.Font.times(),
          bold: pw.Font.timesBold(),
          italic: pw.Font.timesItalic(),
          boldItalic: pw.Font.timesBoldItalic(),
        );
      case ResumeFontFamily.mono:
        return _FontBundle(
          regular: pw.Font.courier(),
          bold: pw.Font.courierBold(),
          italic: pw.Font.courierOblique(),
          boldItalic: pw.Font.courierBoldOblique(),
        );
      case ResumeFontFamily.sans:
      case ResumeFontFamily.calibri:
      case ResumeFontFamily.arial:
      case ResumeFontFamily.verdana:
      case ResumeFontFamily.trebuchet:
      case ResumeFontFamily.inter:
      case ResumeFontFamily.pairedSerifSans:
        return _FontBundle(
          regular: pw.Font.helvetica(),
          bold: pw.Font.helveticaBold(),
          italic: pw.Font.helveticaOblique(),
          boldItalic: pw.Font.helveticaBoldOblique(),
        );
    }
  }

  pw.Font getHeadingFont(ResumeFontFamily family, bool isBold) {
    if (family == ResumeFontFamily.pairedSerifSans ||
        family == ResumeFontFamily.serif ||
        family == ResumeFontFamily.georgia ||
        family == ResumeFontFamily.garamond ||
        family == ResumeFontFamily.cambria) {
      return isBold ? pw.Font.timesBold() : pw.Font.times();
    }
    return isBold ? bold : regular;
  }

  double headingTracking(ResumeFontFamily family, String tplId) {
    if (family == ResumeFontFamily.verdana) return 1.4;
    if (family == ResumeFontFamily.inter || family == ResumeFontFamily.calibri) return 0.9;
    if (family == ResumeFontFamily.garamond) return 1.1;
    if (family == ResumeFontFamily.trebuchet) return 1.0;
    return tplId == 'nordic' ? 1.5 : 0.8;
  }

  double extraLineLeading(ResumeFontFamily family) {
    if (family == ResumeFontFamily.verdana) return 1.0;
    if (family == ResumeFontFamily.georgia || family == ResumeFontFamily.garamond) return 0.6;
    if (family == ResumeFontFamily.inter) return 0.4;
    return 0.0;
  }
}

class PdfGeneratorService {
  /// Sanitizes typographic punctuation so standard offline PDF Type1 fonts
  /// render 100% cleanly without missing-glyph boxes and preserve ATS text extraction.
  static String _safe(String input) {
    return input
        .replaceAll('\u2018', "'")
        .replaceAll('\u2019', "'")
        .replaceAll('\u201C', '"')
        .replaceAll('\u201D', '"')
        .replaceAll('\u2013', '-')
        .replaceAll('\u2014', ' - ')
        .replaceAll('\u2026', '...')
        .replaceAll('\u00A0', ' ')
        .replaceAll('\u2022', '-')
        .replaceAll('×', 'x')
        .replaceAll('→', '->');
  }

  static PdfPageFormat _pageFormat(ResumePaperSize size) {
    return size == ResumePaperSize.letter ? PdfPageFormat.letter : PdfPageFormat.a4;
  }

  static PdfColor _tint(PdfColor base, double factor) {
    // Lighten toward white cleanly for subtle sidebar/callout backgrounds.
    return PdfColor(
      base.red + (1.0 - base.red) * factor,
      base.green + (1.0 - base.green) * factor,
      base.blue + (1.0 - base.blue) * factor,
    );
  }

  Future<Uint8List> generateResumePdf(ResumeDocument doc) async {
    final style = doc.style;
    final fonts = _FontBundle.fromFamily(style.fontFamily);
    final accent = PdfColor.fromInt(style.accentColorValue);
    final ink = style.bodyColorValue != null
        ? PdfColor.fromInt(style.bodyColorValue!)
        : PdfColor.fromInt(0xFF111827);
    final subColor = style.subheadingColorValue != null
        ? PdfColor.fromInt(style.subheadingColorValue!)
        : PdfColor.fromInt(0xFF4B5563);
    final border = PdfColor.fromInt(0xFFD1D5DB);
    final baseSize = style.baseFontSize.clamp(7.5, 12.5);
    final pageFormat = _pageFormat(style.paperSize);

    final pdf = pw.Document(
      title: _safe(doc.contact.fullName.isEmpty ? doc.title : '${doc.contact.fullName} - Resume'),
      author: _safe(doc.contact.fullName),
      creator: 'CV Studio',
    );

    final theme = pw.ThemeData.withFont(
      base: fonts.regular,
      bold: fonts.bold,
      italic: fonts.italic,
      boldItalic: fonts.boldItalic,
    );

    final margin = pw.EdgeInsets.symmetric(
      horizontal: style.marginHorizontal.clamp(16.0, 60.0),
      vertical: style.marginVertical.clamp(14.0, 56.0),
    );

    final tplId = style.templateId;

    // Two-column layouts use pw.Partitions so multi-page resumes flow cleanly without overflow.
    if (tplId == 'twoColRight' || tplId == 'twoColLeft') {
      final isLeft = tplId == 'twoColLeft';
      pdf.addPage(
        pw.MultiPage(
          theme: theme,
          pageFormat: pageFormat,
          margin: margin,
          build: (context) {
            final header = _buildHeader(doc, fonts, accent, ink, subColor, border, baseSize, tplId);
            final sideTypes = <SectionType>{
              SectionType.skills,
              SectionType.education,
              SectionType.certifications,
              SectionType.languages,
              SectionType.awards,
            };
            final ordered = doc.sectionOrder.where((s) => s.visible).toList();
            final mainSections = ordered.where((s) => !sideTypes.contains(s.type)).toList();
            final sideSections = ordered.where((s) => sideTypes.contains(s.type)).toList();

            final availableWidth = pageFormat.width - (margin.left + margin.right);
            final gap = 16.0;
            final sideWidth = (availableWidth * 0.32).clamp(130.0, 200.0);
            final mainWidth = availableWidth - sideWidth - gap;

            final mainWidgets = <pw.Widget>[
              for (final meta in mainSections)
                ..._buildSection(doc, meta, fonts, accent, ink, subColor, border, baseSize, tplId),
            ];
            final sideWidgets = <pw.Widget>[
              for (final meta in sideSections)
                ..._buildSection(doc, meta, fonts, accent, ink, subColor, border, baseSize * 0.96, tplId),
            ];

            final sideBox = pw.Partition(
              width: sideWidth,
              child: pw.Container(
                padding: isLeft ? const pw.EdgeInsets.all(10) : const pw.EdgeInsets.only(left: 10),
                decoration: isLeft
                    ? pw.BoxDecoration(
                        color: _tint(accent, 0.92),
                        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                      )
                    : pw.BoxDecoration(
                        border: pw.Border(left: pw.BorderSide(color: border, width: 0.7)),
                      ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: sideWidgets,
                ),
              ),
            );

            final mainBox = pw.Partition(
              width: mainWidth,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: mainWidgets,
              ),
            );

            return [
              header,
              pw.SizedBox(height: style.sectionSpacing),
              pw.Partitions(
                children: isLeft
                    ? [sideBox, pw.Partition(width: gap, child: pw.SizedBox()), mainBox]
                    : [mainBox, pw.Partition(width: gap, child: pw.SizedBox()), sideBox],
              ),
            ];
          },
        ),
      );
      return pdf.save();
    }

    // Reorder subtly for specialized templates if user kept default order (never hides anything)
    List<ResumeSectionMeta> effectiveOrder = doc.sectionOrder.where((s) => s.visible).toList();
    if (tplId == 'fresher') {
      effectiveOrder = _prioritizeTypes(effectiveOrder, [
        SectionType.summary,
        SectionType.education,
        SectionType.projects,
        SectionType.skills,
        SectionType.experience,
      ]);
    } else if (tplId == 'healthcare') {
      effectiveOrder = _prioritizeTypes(effectiveOrder, [
        SectionType.summary,
        SectionType.certifications,
        SectionType.experience,
        SectionType.education,
        SectionType.skills,
      ]);
    } else if (tplId == 'techSwe') {
      effectiveOrder = _prioritizeTypes(effectiveOrder, [
        SectionType.summary,
        SectionType.skills,
        SectionType.experience,
        SectionType.projects,
        SectionType.education,
      ]);
    }

    pdf.addPage(
      pw.MultiPage(
        theme: theme,
        pageFormat: pageFormat,
        margin: margin,
        build: (context) {
          final widgets = <pw.Widget>[
            _buildHeader(doc, fonts, accent, ink, subColor, border, baseSize, tplId),
            pw.SizedBox(height: style.sectionSpacing * 0.9),
          ];
          for (final meta in effectiveOrder) {
            widgets.addAll(
              _buildSection(doc, meta, fonts, accent, ink, subColor, border, baseSize, tplId),
            );
          }
          return widgets;
        },
      ),
    );

    return pdf.save();
  }

  List<ResumeSectionMeta> _prioritizeTypes(
    List<ResumeSectionMeta> input,
    List<SectionType> priority,
  ) {
    final result = <ResumeSectionMeta>[];
    final used = <String>{};
    for (final p in priority) {
      for (final s in input) {
        if (s.type == p && !used.contains(s.id)) {
          result.add(s);
          used.add(s.id);
        }
      }
    }
    for (final s in input) {
      if (!used.contains(s.id)) result.add(s);
    }
    return result;
  }

  pw.Widget _buildHeader(
    ResumeDocument doc,
    _FontBundle fonts,
    PdfColor accent,
    PdfColor ink,
    PdfColor muted,
    PdfColor border,
    double baseSize,
    String tplId,
  ) {
    final name = _safe(doc.contact.visibleFullName.trim().isEmpty
        ? (doc.contact.isVisible('fullName') ? 'Your Name' : '')
        : doc.contact.visibleFullName.trim());
    final headline = _safe(doc.contact.visibleHeadline.trim());
    final contacts = doc.contact.contactLineItems.map(_safe).toList();

    final nameSize = tplId == 'compact' ? baseSize + 9.5 : baseSize + 12;

    if (tplId == 'executive') {
      return pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: pw.BoxDecoration(
          color: accent,
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(3)),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              name.toUpperCase(),
              style: pw.TextStyle(
                font: fonts.bold,
                fontSize: nameSize,
                color: PdfColors.white,
                letterSpacing: 1.0,
              ),
            ),
            if (headline.isNotEmpty) ...[
              pw.SizedBox(height: 2),
              pw.Text(
                headline,
                style: pw.TextStyle(
                  font: fonts.regular,
                  fontSize: baseSize + 1.5,
                  color: _tint(accent, 0.85),
                ),
              ),
            ],
            if (contacts.isNotEmpty) ...[
              pw.SizedBox(height: 6),
              pw.Text(
                contacts.join('  |  '),
                style: pw.TextStyle(
                  font: fonts.regular,
                  fontSize: baseSize - 0.8,
                  color: PdfColors.white,
                ),
              ),
            ],
          ],
        ),
      );
    }

    if (tplId == 'harvard' || tplId == 'consultant') {
      return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(
            name,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              font: fonts.bold,
              fontSize: nameSize,
              color: doc.style.nameColorValue != null ? PdfColor.fromInt(doc.style.nameColorValue!) : ink,
              letterSpacing: tplId == 'harvard' ? 0.4 : 0.9,
            ),
          ),
          if (headline.isNotEmpty) ...[
            pw.SizedBox(height: 2),
            pw.Text(
              headline,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(
                font: fonts.italic,
                fontSize: baseSize + 0.8,
                color: accent,
              ),
            ),
          ],
          if (contacts.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              contacts.join('  |  '),
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: baseSize - 0.7, color: muted),
            ),
          ],
          pw.SizedBox(height: 6),
          pw.Container(height: 1.2, color: accent),
        ],
      );
    }

    if (tplId == 'corporateSplit') {
      return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                flex: 3,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      name,
                      style: pw.TextStyle(font: fonts.bold, fontSize: nameSize, color: doc.style.nameColorValue != null ? PdfColor.fromInt(doc.style.nameColorValue!) : ink),
                    ),
                    if (headline.isNotEmpty)
                      pw.Text(
                        headline,
                        style: pw.TextStyle(font: fonts.bold, fontSize: baseSize + 1, color: accent),
                      ),
                  ],
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Expanded(
                flex: 2,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    for (final c in contacts.take(5))
                      pw.Text(
                        c,
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(fontSize: baseSize - 1.0, color: muted, height: 1.25),
                      ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Container(height: 2.0, color: accent),
        ],
      );
    }

    if (tplId == 'editorial') {
      return pw.Container(
        padding: const pw.EdgeInsets.only(left: 10),
        decoration: pw.BoxDecoration(
          border: pw.Border(left: pw.BorderSide(color: accent, width: 3.5)),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              name,
              style: pw.TextStyle(font: fonts.bold, fontSize: nameSize, color: doc.style.nameColorValue != null ? PdfColor.fromInt(doc.style.nameColorValue!) : ink),
            ),
            if (headline.isNotEmpty) ...[
              pw.SizedBox(height: 2),
              pw.Text(
                headline,
                style: pw.TextStyle(font: fonts.italic, fontSize: baseSize + 1.2, color: accent),
              ),
            ],
            if (contacts.isNotEmpty) ...[
              pw.SizedBox(height: 4),
              pw.Text(
                contacts.join('  •  ').replaceAll('•', '|'),
                style: pw.TextStyle(fontSize: baseSize - 0.8, color: muted),
              ),
            ],
          ],
        ),
      );
    }

    // Default clean left-aligned header (classic, modernMinimal, techSwe, compact, twoCol*, nordic, fresher, healthcare, timeline)
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          tplId == 'nordic' ? name.toUpperCase() : name,
          style: pw.TextStyle(
            font: fonts.bold,
            fontSize: nameSize,
            color: doc.style.nameColorValue != null ? PdfColor.fromInt(doc.style.nameColorValue!) : ((tplId == 'modernMinimal' || tplId == 'techSwe' || tplId == 'healthcare') ? accent : ink),
            letterSpacing: tplId == 'nordic' ? 1.8 : 0.2,
          ),
        ),
        if (headline.isNotEmpty) ...[
          pw.SizedBox(height: 2),
          pw.Text(
            headline,
            style: pw.TextStyle(
              font: fonts.bold,
              fontSize: baseSize + 1.0,
              color: tplId == 'classic' ? muted : ink,
            ),
          ),
        ],
        if (contacts.isNotEmpty) ...[
          pw.SizedBox(height: 4),
          pw.Text(
            contacts.join('  |  '),
            style: pw.TextStyle(fontSize: baseSize - 0.8, color: muted, height: 1.25),
          ),
        ],
        pw.SizedBox(height: tplId == 'compact' ? 4 : 6),
        pw.Container(
          height: tplId == 'modernMinimal' || tplId == 'techSwe' ? 1.5 : 0.9,
          color: tplId == 'nordic' ? border : accent,
        ),
      ],
    );
  }

  pw.Widget _buildSectionHeading(
    String rawTitle,
    ResumeStyle style,
    _FontBundle fonts,
    PdfColor accent,
    PdfColor ink,
    PdfColor border,
    double baseSize,
    String tplId,
  ) {
    final text = _safe(style.effectiveUppercaseHeadings ? rawTitle.toUpperCase() : rawTitle);
    final headingColor = style.headingColorValue != null
        ? PdfColor.fromInt(style.headingColorValue!)
        : ((tplId == 'classic' || tplId == 'harvard') ? ink : accent);
    final headingStyle = pw.TextStyle(
      font: fonts.getHeadingFont(style.fontFamily, style.effectiveBoldHeadings),
      fontSize: (baseSize + style.headingSizeOffset).clamp(7.5, 18.0),
      color: headingColor,
      letterSpacing: fonts.headingTracking(style.fontFamily, tplId),
    );
    final divWidth = style.dividerThickness.clamp(0.3, 2.5);

    if (tplId == 'editorial') {
      return pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 5),
        padding: const pw.EdgeInsets.only(left: 6),
        decoration: style.effectiveShowDividers
            ? pw.BoxDecoration(
                border: pw.Border(left: pw.BorderSide(color: accent, width: (divWidth * 2.2).clamp(1.2, 4.0))),
              )
            : null,
        child: pw.Text(text, style: headingStyle),
      );
    }

    if (tplId == 'consultant' || tplId == 'techSwe') {
      return pw.Container(
        width: double.infinity,
        margin: const pw.EdgeInsets.only(bottom: 5),
        padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 2.5),
        decoration: pw.BoxDecoration(
          color: _tint(accent, 0.92),
          border: style.effectiveShowDividers
              ? pw.Border(bottom: pw.BorderSide(color: accent, width: divWidth))
              : null,
        ),
        child: pw.Text(text, style: headingStyle),
      );
    }

    return pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(bottom: 4.5),
      padding: const pw.EdgeInsets.only(bottom: 2),
      decoration: style.effectiveShowDividers
          ? pw.BoxDecoration(
              border: pw.Border(
                bottom: pw.BorderSide(
                  color: (tplId == 'nordic' || tplId == 'classic') ? border : accent,
                  width: divWidth,
                ),
              ),
            )
          : null,
      child: pw.Text(text, style: headingStyle),
    );
  }

  pw.Widget _bulletRow(
    String text,
    double baseSize,
    double lineHeight,
    PdfColor ink,
    PdfColor accent, {
    pw.Font? font,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 1.8, left: 2),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: 3.2,
            height: 3.2,
            margin: pw.EdgeInsets.only(top: baseSize * 0.48, right: 6),
            decoration: pw.BoxDecoration(color: accent, shape: pw.BoxShape.circle),
          ),
          pw.Expanded(
            child: pw.Text(
              _safe(text.trim()),
              style: pw.TextStyle(font: font, fontSize: baseSize, color: ink, lineSpacing: lineHeight),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _entryHeader(
    String title,
    String subtitle,
    String dateText,
    String location,
    _FontBundle fonts,
    ResumeStyle style,
    PdfColor ink,
    PdfColor muted,
    double baseSize,
    String tplId,
  ) {
    final safeTitle = _safe(title);
    final safeSub = _safe(subtitle);
    final safeDate = _safe(dateText);
    final safeLoc = _safe(location);

    final titleColor = style.subheadingColorValue != null
        ? PdfColor.fromInt(style.subheadingColorValue!)
        : ink;
    final titleFont = style.effectiveBoldSubheadings ? fonts.bold : fonts.regular;
    final subFont = style.effectiveItalicSubheadings
        ? (style.effectiveBoldBodyText ? fonts.boldItalic : fonts.italic)
        : (style.effectiveBoldBodyText ? fonts.bold : fonts.regular);
    final titleSize = (baseSize + style.subheadingSizeOffset).clamp(7.0, 16.0);

    if (tplId == 'timeline') {
      return pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 92,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (safeDate.isNotEmpty)
                  pw.Text(
                    safeDate,
                    style: pw.TextStyle(font: titleFont, fontSize: baseSize - 0.8, color: muted),
                  ),
                if (safeLoc.isNotEmpty)
                  pw.Text(
                    safeLoc,
                    style: pw.TextStyle(fontSize: baseSize - 1.1, color: muted),
                  ),
              ],
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(safeTitle, style: pw.TextStyle(font: titleFont, fontSize: titleSize, color: titleColor)),
                if (safeSub.isNotEmpty)
                  pw.Text(safeSub, style: pw.TextStyle(font: subFont, fontSize: baseSize - 0.2, color: muted)),
              ],
            ),
          ),
        ],
      );
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Text(
                safeTitle,
                style: pw.TextStyle(font: titleFont, fontSize: titleSize, color: titleColor),
              ),
            ),
            if (safeDate.isNotEmpty) ...[
              pw.SizedBox(width: 8),
              pw.Text(
                safeDate,
                style: pw.TextStyle(font: titleFont, fontSize: baseSize - 0.6, color: muted),
              ),
            ],
          ],
        ),
        if (safeSub.isNotEmpty || safeLoc.isNotEmpty)
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Text(
                  safeSub,
                  style: pw.TextStyle(font: subFont, fontSize: baseSize - 0.2, color: muted),
                ),
              ),
              if (safeLoc.isNotEmpty) ...[
                pw.SizedBox(width: 8),
                pw.Text(
                  safeLoc,
                  style: pw.TextStyle(fontSize: baseSize - 0.8, color: muted),
                ),
              ],
            ],
          ),
      ],
    );
  }

  List<pw.Widget> _buildSection(
    ResumeDocument doc,
    ResumeSectionMeta meta,
    _FontBundle fonts,
    PdfColor accent,
    PdfColor ink,
    PdfColor muted,
    PdfColor border,
    double baseSize,
    String tplId,
  ) {
    final style = doc.style;
    final df = style.dateFormat;
    final lineSpacing = (((style.lineHeight - 1.0) * baseSize) + fonts.extraLineLeading(style.fontFamily)).clamp(0.5, 8.0);
    final gap = style.sectionSpacing.clamp(4.0, 22.0);
    final bodyFont = style.effectiveBoldBodyText ? fonts.bold : fonts.regular;
    final out = <pw.Widget>[];

    pw.Widget bullet(String text, double sz) =>
        _bulletRow(text, sz, lineSpacing, ink, accent, font: bodyFont);

    void addHeading() {
      out.add(_buildSectionHeading(meta.title, style, fonts, accent, ink, border, baseSize, tplId));
    }

    switch (meta.type) {
      case SectionType.summary:
        if (doc.summary.trim().isEmpty) return [];
        addHeading();
        final summaryText = pw.Text(
          _safe(doc.summary.trim()),
          style: pw.TextStyle(font: bodyFont, fontSize: baseSize, color: ink, lineSpacing: lineSpacing),
        );
        if (tplId == 'consultant') {
          out.add(
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(7),
              decoration: pw.BoxDecoration(
                color: _tint(accent, 0.95),
                border: pw.Border(left: pw.BorderSide(color: accent, width: 2.0)),
              ),
              child: summaryText,
            ),
          );
        } else {
          out.add(summaryText);
        }
        out.add(pw.SizedBox(height: gap));
        return out;

      case SectionType.experience:
        if (doc.experience.isEmpty) return [];
        addHeading();
        for (int i = 0; i < doc.experience.length; i++) {
          final e = doc.experience[i];
          final role = e.isVisible('role') ? e.role : '';
          final company = e.isVisible('company') ? e.company : '';
          final loc = e.isVisible('location') ? e.location : '';
          final range = e.isVisible('date')
              ? DateFormatter.formatRange(e.startDate, e.endDate, df, isCurrent: e.isCurrent)
              : '';
          final entryCol = pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (role.isNotEmpty || company.isNotEmpty || loc.isNotEmpty || range.isNotEmpty)
                _entryHeader(role, company, range, loc, fonts, style, ink, muted, baseSize, tplId),
              if (e.isVisible('bullets'))
                for (final b in e.bullets.where((b) => b.trim().isNotEmpty))
                  tplId == 'timeline'
                      ? pw.Padding(
                          padding: const pw.EdgeInsets.only(left: 100),
                          child: bullet(b, baseSize),
                        )
                      : bullet(b, baseSize),
              if (i < doc.experience.length - 1) pw.SizedBox(height: gap * 0.6),
            ],
          );
          out.add(entryCol);
        }
        out.add(pw.SizedBox(height: gap));
        return out;

      case SectionType.education:
        if (doc.education.isEmpty) return [];
        addHeading();
        for (int i = 0; i < doc.education.length; i++) {
          final ed = doc.education[i];
          final inst = ed.isVisible('institution') ? ed.institution : '';
          final degree = ed.isVisible('degree')
              ? [ed.degree, ed.field].where((s) => s.trim().isNotEmpty).join(' in ')
              : '';
          final loc = ed.isVisible('location') ? ed.location : '';
          final range = ed.isVisible('date') ? DateFormatter.formatRange(ed.startDate, ed.endDate, df) : '';
          if (inst.isNotEmpty || degree.isNotEmpty || loc.isNotEmpty || range.isNotEmpty) {
            out.add(
              _entryHeader(inst, degree, range, loc, fonts, style, ink, muted, baseSize, tplId),
            );
          }
          if (ed.isVisible('gpa') && ed.gpa.trim().isNotEmpty) {
            out.add(
              pw.Padding(
                padding: const pw.EdgeInsets.only(top: 1.5),
                child: pw.Text(
                  _safe('GPA: ${ed.gpa.trim()}'),
                  style: pw.TextStyle(font: bodyFont, fontSize: baseSize - 0.3, color: muted),
                ),
              ),
            );
          }
          if (ed.isVisible('highlights')) {
            for (final h in ed.highlights.where((h) => h.trim().isNotEmpty)) {
              out.add(bullet(h, baseSize - 0.2));
            }
          }
          if (i < doc.education.length - 1) pw.SizedBox(height: gap * 0.5);
        }
        out.add(pw.SizedBox(height: gap));
        return out;

      case SectionType.skills:
        final groups = doc.skills.where((g) => g.isVisible('items') && g.items.any((s) => s.trim().isNotEmpty)).toList();
        if (groups.isEmpty) return [];
        addHeading();
        for (final g in groups) {
          final listStr = g.items.where((s) => s.trim().isNotEmpty).map(_safe).join(', ');
          out.add(
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 2.5),
              child: pw.RichText(
                text: pw.TextSpan(
                  style: pw.TextStyle(font: bodyFont, fontSize: baseSize, color: ink, lineSpacing: lineSpacing),
                  children: [
                    if (g.isVisible('category') && g.category.trim().isNotEmpty)
                      pw.TextSpan(
                        text: _safe('${g.category.trim()}: '),
                        style: pw.TextStyle(font: fonts.bold, color: ink),
                      ),
                    pw.TextSpan(text: listStr),
                  ],
                ),
              ),
            ),
          );
        }
        out.add(pw.SizedBox(height: gap));
        return out;

      case SectionType.projects:
        if (doc.projects.isEmpty) return [];
        addHeading();
        for (int i = 0; i < doc.projects.length; i++) {
          final p = doc.projects[i];
          final name = p.isVisible('name') ? p.name : '';
          final range = p.isVisible('date') ? DateFormatter.formatRange(p.startDate, p.endDate, df) : '';
          final sub = [
            if (p.isVisible('role')) p.role,
            if (p.isVisible('technologies')) p.technologies,
            if (p.isVisible('link')) p.link,
          ].where((s) => s.trim().isNotEmpty).join(' | ');
          if (name.isNotEmpty || sub.isNotEmpty || range.isNotEmpty) {
            out.add(_entryHeader(name, sub, range, '', fonts, style, ink, muted, baseSize, tplId));
          }
          if (p.isVisible('bullets')) {
            for (final b in p.bullets.where((b) => b.trim().isNotEmpty)) {
              out.add(bullet(b, baseSize));
            }
          }
          if (i < doc.projects.length - 1) pw.SizedBox(height: gap * 0.5);
        }
        out.add(pw.SizedBox(height: gap));
        return out;

      case SectionType.certifications:
        if (doc.certifications.isEmpty) return [];
        addHeading();
        for (final c in doc.certifications) {
          final name = c.isVisible('name') ? c.name : '';
          final details = [
            if (c.isVisible('issuer')) c.issuer,
            if (c.isVisible('credentialId') && c.credentialId.trim().isNotEmpty) 'ID: ${c.credentialId.trim()}',
          ].where((s) => s.trim().isNotEmpty).join(' | ');
          final date = c.isVisible('date') ? DateFormatter.format(c.date, df) : '';
          if (name.isEmpty && details.isEmpty && date.isEmpty) continue;
          out.add(
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 3),
              child: _entryHeader(name, details, date, '', fonts, style, ink, muted, baseSize - 0.1, 'classic'),
            ),
          );
        }
        out.add(pw.SizedBox(height: gap));
        return out;

      case SectionType.awards:
        if (doc.awards.isEmpty) return [];
        addHeading();
        for (final a in doc.awards) {
          final title = a.isVisible('title') ? a.title : '';
          final issuer = a.isVisible('issuer') ? a.issuer : '';
          final date = a.isVisible('date') ? DateFormatter.format(a.date, df) : '';
          if (title.isNotEmpty || issuer.isNotEmpty || date.isNotEmpty) {
            out.add(_entryHeader(title, issuer, date, '', fonts, style, ink, muted, baseSize, 'classic'));
          }
          if (a.isVisible('description') && a.description.trim().isNotEmpty) {
            out.add(
              pw.Padding(
                padding: const pw.EdgeInsets.only(top: 1, bottom: 3),
                child: pw.Text(
                  _safe(a.description.trim()),
                  style: pw.TextStyle(font: bodyFont, fontSize: baseSize - 0.2, color: ink, lineSpacing: lineSpacing),
                ),
              ),
            );
          }
        }
        out.add(pw.SizedBox(height: gap));
        return out;

      case SectionType.languages:
        final items = doc.languages.where((l) => l.name.trim().isNotEmpty).toList();
        if (items.isEmpty) return [];
        addHeading();
        out.add(
          pw.Wrap(
            spacing: 12,
            runSpacing: 3,
            children: [
              for (final l in items)
                pw.RichText(
                  text: pw.TextSpan(
                    style: pw.TextStyle(fontSize: baseSize, color: ink),
                    children: [
                      pw.TextSpan(text: _safe(l.name.trim()), style: pw.TextStyle(font: fonts.bold)),
                      if (l.isVisible('proficiency') && l.proficiency.trim().isNotEmpty)
                        pw.TextSpan(
                          text: _safe(' (${l.proficiency.trim()})'),
                          style: pw.TextStyle(color: muted),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
        out.add(pw.SizedBox(height: gap));
        return out;

      case SectionType.publications:
        if (doc.publications.isEmpty) return [];
        addHeading();
        for (final pub in doc.publications) {
          final title = pub.isVisible('title') ? pub.title : '';
          final sub = [
            if (pub.isVisible('publisher')) pub.publisher,
            if (pub.isVisible('link')) pub.link,
          ].where((s) => s.trim().isNotEmpty).join(' | ');
          final date = pub.isVisible('date') ? DateFormatter.format(pub.date, df) : '';
          if (title.isNotEmpty || sub.isNotEmpty || date.isNotEmpty) {
            out.add(_entryHeader(title, sub, date, '', fonts, style, ink, muted, baseSize, 'classic'));
          }
          if (pub.isVisible('summary') && pub.summary.trim().isNotEmpty) {
            out.add(
              pw.Padding(
                padding: const pw.EdgeInsets.only(top: 1, bottom: 3),
                child: pw.Text(
                  _safe(pub.summary.trim()),
                  style: pw.TextStyle(font: bodyFont, fontSize: baseSize - 0.2, color: ink, lineSpacing: lineSpacing),
                ),
              ),
            );
          }
        }
        out.add(pw.SizedBox(height: gap));
        return out;

      case SectionType.volunteer:
        if (doc.volunteer.isEmpty) return [];
        addHeading();
        for (int i = 0; i < doc.volunteer.length; i++) {
          final v = doc.volunteer[i];
          final role = v.isVisible('role') ? v.role : '';
          final org = v.isVisible('organization') ? v.organization : '';
          final loc = v.isVisible('location') ? v.location : '';
          final range = v.isVisible('date') ? DateFormatter.formatRange(v.startDate, v.endDate, df) : '';
          if (role.isNotEmpty || org.isNotEmpty || loc.isNotEmpty || range.isNotEmpty) {
            out.add(_entryHeader(role, org, range, loc, fonts, style, ink, muted, baseSize, tplId));
          }
          if (v.isVisible('bullets')) {
            for (final b in v.bullets.where((b) => b.trim().isNotEmpty)) {
              out.add(bullet(b, baseSize));
            }
          }
          if (i < doc.volunteer.length - 1) pw.SizedBox(height: gap * 0.5);
        }
        out.add(pw.SizedBox(height: gap));
        return out;

      case SectionType.custom:
        final cs = doc.findCustomSection(meta.id);
        if (cs == null || cs.items.isEmpty) return [];
        addHeading();
        for (int i = 0; i < cs.items.length; i++) {
          final it = cs.items[i];
          final heading = it.isVisible('heading') ? it.heading : '';
          final sub = it.isVisible('subheading') ? it.subheading : '';
          final date = it.isVisible('date') ? DateFormatter.format(it.date, df) : '';
          if (heading.isNotEmpty || sub.isNotEmpty || date.isNotEmpty) {
            out.add(_entryHeader(heading, sub, date, '', fonts, style, ink, muted, baseSize, 'classic'));
          }
          if (it.isVisible('bullets')) {
            for (final b in it.bullets.where((b) => b.trim().isNotEmpty)) {
              out.add(bullet(b, baseSize));
            }
          }
          if (i < cs.items.length - 1) pw.SizedBox(height: gap * 0.5);
        }
        out.add(pw.SizedBox(height: gap));
        return out;
    }
  }

  Future<Uint8List> generateCoverLetterPdf(CoverLetterDocument letter, ResumeDocument resume) async {
    final style = resume.style;
    final fonts = _FontBundle.fromFamily(style.fontFamily);
    final accent = PdfColor.fromInt(style.accentColorValue);
    final ink = PdfColor.fromInt(0xFF111827);
    final muted = PdfColor.fromInt(0xFF4B5563);
    final pageFormat = _pageFormat(style.paperSize);

    final pdf = pw.Document(
      title: _safe(letter.title),
      author: _safe(resume.contact.fullName),
      creator: 'CV Studio',
    );

    final theme = pw.ThemeData.withFont(
      base: fonts.regular,
      bold: fonts.bold,
      italic: fonts.italic,
      boldItalic: fonts.boldItalic,
    );

    final name = _safe(resume.contact.fullName.trim().isEmpty ? 'Your Name' : resume.contact.fullName.trim());
    final contacts = resume.contact.contactLineItems.map(_safe).toList();

    pdf.addPage(
      pw.MultiPage(
        theme: theme,
        pageFormat: pageFormat,
        margin: const pw.EdgeInsets.symmetric(horizontal: 48, vertical: 44),
        build: (context) => [
          pw.Text(name, style: pw.TextStyle(font: fonts.bold, fontSize: 22, color: accent)),
          if (resume.contact.headline.trim().isNotEmpty)
            pw.Text(_safe(resume.contact.headline.trim()), style: pw.TextStyle(font: fonts.bold, fontSize: 10.5, color: ink)),
          if (contacts.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(contacts.join('  |  '), style: pw.TextStyle(fontSize: 9, color: muted)),
          ],
          pw.SizedBox(height: 8),
          pw.Container(height: 1.5, color: accent),
          pw.SizedBox(height: 22),
          if (letter.date.trim().isNotEmpty) ...[
            pw.Text(_safe(letter.date.trim()), style: pw.TextStyle(fontSize: 10, color: muted)),
            pw.SizedBox(height: 16),
          ],
          for (final line in [
            letter.recipientName,
            letter.recipientTitle,
            letter.companyName,
            letter.companyAddress,
          ])
            if (line.trim().isNotEmpty)
              pw.Text(_safe(line.trim()), style: pw.TextStyle(fontSize: 10, color: ink, lineSpacing: 2)),
          pw.SizedBox(height: 18),
          if (letter.salutation.trim().isNotEmpty) ...[
            pw.Text(_safe(letter.salutation.trim()), style: pw.TextStyle(font: fonts.bold, fontSize: 10.5, color: ink)),
            pw.SizedBox(height: 12),
          ],
          for (final para in letter.body.split(RegExp(r'\n\s*\n')))
            if (para.trim().isNotEmpty) ...[
              pw.Text(
                _safe(para.trim()),
                style: pw.TextStyle(fontSize: 10.5, color: ink, lineSpacing: 4.5),
              ),
              pw.SizedBox(height: 12),
            ],
          pw.SizedBox(height: 12),
          if (letter.closing.trim().isNotEmpty)
            pw.Text(_safe(letter.closing.trim()), style: pw.TextStyle(fontSize: 10.5, color: ink)),
          pw.SizedBox(height: 18),
          pw.Text(name, style: pw.TextStyle(font: fonts.bold, fontSize: 11, color: accent)),
        ],
      ),
    );

    return pdf.save();
  }
}
