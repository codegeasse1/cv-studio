import '../models/cover_letter_model.dart';
import '../models/resume_models.dart';
import 'date_formatter.dart';

class PlainTextExporter {
  /// Produces clean, linear plain text reflecting the exact reading order
  /// an Applicant Tracking System (ATS) parses from a resume.
  static String exportResume(ResumeDocument doc) {
    final buf = StringBuffer();
    final df = doc.style.dateFormat;

    void addBlank() {
      if (buf.isNotEmpty) buf.writeln();
    }

    // Header
    if (doc.contact.fullName.trim().isNotEmpty) {
      buf.writeln(doc.contact.fullName.trim().toUpperCase());
    }
    if (doc.contact.headline.trim().isNotEmpty) {
      buf.writeln(doc.contact.headline.trim());
    }
    final contacts = doc.contact.contactLineItems;
    if (contacts.isNotEmpty) {
      buf.writeln(contacts.join(' | '));
    }

    for (final meta in doc.sectionOrder) {
      if (!meta.visible) continue;
      final heading = doc.style.uppercaseHeadings ? meta.title.toUpperCase() : meta.title;

      switch (meta.type) {
        case SectionType.summary:
          if (doc.summary.trim().isEmpty) break;
          addBlank();
          buf.writeln(heading);
          buf.writeln('-' * heading.length);
          buf.writeln(doc.summary.trim());
          break;

        case SectionType.experience:
          if (doc.experience.isEmpty) break;
          addBlank();
          buf.writeln(heading);
          buf.writeln('-' * heading.length);
          for (final item in doc.experience) {
            final title = [item.role, item.company].where((s) => s.trim().isNotEmpty).join(' — ');
            final range = DateFormatter.formatRange(item.startDate, item.endDate, df, isCurrent: item.isCurrent);
            buf.writeln([title, item.location, range].where((s) => s.trim().isNotEmpty).join(' | '));
            for (final b in item.bullets) {
              if (b.trim().isNotEmpty) buf.writeln('• ${b.trim()}');
            }
            buf.writeln();
          }
          break;

        case SectionType.education:
          if (doc.education.isEmpty) break;
          addBlank();
          buf.writeln(heading);
          buf.writeln('-' * heading.length);
          for (final item in doc.education) {
            final degreeLine = [item.degree, item.field].where((s) => s.trim().isNotEmpty).join(' in ');
            final range = DateFormatter.formatRange(item.startDate, item.endDate, df);
            buf.writeln([item.institution, degreeLine, item.location, range]
                .where((s) => s.trim().isNotEmpty)
                .join(' | '));
            if (item.gpa.trim().isNotEmpty) buf.writeln('GPA: ${item.gpa.trim()}');
            for (final h in item.highlights) {
              if (h.trim().isNotEmpty) buf.writeln('• ${h.trim()}');
            }
          }
          break;

        case SectionType.skills:
          if (doc.skills.isEmpty) break;
          addBlank();
          buf.writeln(heading);
          buf.writeln('-' * heading.length);
          for (final g in doc.skills) {
            final items = g.items.where((s) => s.trim().isNotEmpty).join(', ');
            if (items.isEmpty) continue;
            if (g.category.trim().isNotEmpty) {
              buf.writeln('${g.category.trim()}: $items');
            } else {
              buf.writeln(items);
            }
          }
          break;

        case SectionType.projects:
          if (doc.projects.isEmpty) break;
          addBlank();
          buf.writeln(heading);
          buf.writeln('-' * heading.length);
          for (final p in doc.projects) {
            final range = DateFormatter.formatRange(p.startDate, p.endDate, df);
            buf.writeln([p.name, p.role, p.technologies, range, p.link]
                .where((s) => s.trim().isNotEmpty)
                .join(' | '));
            for (final b in p.bullets) {
              if (b.trim().isNotEmpty) buf.writeln('• ${b.trim()}');
            }
          }
          break;

        case SectionType.certifications:
          if (doc.certifications.isEmpty) break;
          addBlank();
          buf.writeln(heading);
          buf.writeln('-' * heading.length);
          for (final c in doc.certifications) {
            final idPart = c.credentialId.trim().isNotEmpty ? 'ID: ${c.credentialId.trim()}' : '';
            buf.writeln([c.name, c.issuer, DateFormatter.format(c.date, df), idPart]
                .where((s) => s.trim().isNotEmpty)
                .join(' | '));
          }
          break;

        case SectionType.awards:
          if (doc.awards.isEmpty) break;
          addBlank();
          buf.writeln(heading);
          buf.writeln('-' * heading.length);
          for (final a in doc.awards) {
            buf.writeln([a.title, a.issuer, DateFormatter.format(a.date, df)]
                .where((s) => s.trim().isNotEmpty)
                .join(' | '));
            if (a.description.trim().isNotEmpty) buf.writeln(a.description.trim());
          }
          break;

        case SectionType.languages:
          if (doc.languages.isEmpty) break;
          addBlank();
          buf.writeln(heading);
          buf.writeln('-' * heading.length);
          buf.writeln(doc.languages
              .where((l) => l.name.trim().isNotEmpty)
              .map((l) => l.proficiency.trim().isNotEmpty ? '${l.name.trim()} (${l.proficiency.trim()})' : l.name.trim())
              .join(', '));
          break;

        case SectionType.publications:
          if (doc.publications.isEmpty) break;
          addBlank();
          buf.writeln(heading);
          buf.writeln('-' * heading.length);
          for (final pub in doc.publications) {
            buf.writeln([pub.title, pub.publisher, DateFormatter.format(pub.date, df), pub.link]
                .where((s) => s.trim().isNotEmpty)
                .join(' | '));
            if (pub.summary.trim().isNotEmpty) buf.writeln(pub.summary.trim());
          }
          break;

        case SectionType.volunteer:
          if (doc.volunteer.isEmpty) break;
          addBlank();
          buf.writeln(heading);
          buf.writeln('-' * heading.length);
          for (final v in doc.volunteer) {
            final range = DateFormatter.formatRange(v.startDate, v.endDate, df);
            buf.writeln([v.role, v.organization, v.location, range]
                .where((s) => s.trim().isNotEmpty)
                .join(' | '));
            for (final b in v.bullets) {
              if (b.trim().isNotEmpty) buf.writeln('• ${b.trim()}');
            }
          }
          break;

        case SectionType.custom:
          final cs = doc.findCustomSection(meta.id);
          if (cs == null || cs.items.isEmpty) break;
          addBlank();
          buf.writeln(heading);
          buf.writeln('-' * heading.length);
          for (final it in cs.items) {
            buf.writeln([it.heading, it.subheading, DateFormatter.format(it.date, df)]
                .where((s) => s.trim().isNotEmpty)
                .join(' | '));
            for (final b in it.bullets) {
              if (b.trim().isNotEmpty) buf.writeln('• ${b.trim()}');
            }
          }
          break;
      }
    }

    return buf.toString().trim();
  }

  static String exportCoverLetter(CoverLetterDocument letter, ContactInfo contact) {
    final buf = StringBuffer();
    if (contact.fullName.trim().isNotEmpty) buf.writeln(contact.fullName.trim());
    final contacts = contact.contactLineItems;
    if (contacts.isNotEmpty) buf.writeln(contacts.join(' | '));
    buf.writeln();
    if (letter.date.trim().isNotEmpty) {
      buf.writeln(letter.date.trim());
      buf.writeln();
    }
    for (final line in [
      letter.recipientName,
      letter.recipientTitle,
      letter.companyName,
      letter.companyAddress,
    ]) {
      if (line.trim().isNotEmpty) buf.writeln(line.trim());
    }
    buf.writeln();
    if (letter.salutation.trim().isNotEmpty) {
      buf.writeln(letter.salutation.trim());
      buf.writeln();
    }
    if (letter.body.trim().isNotEmpty) {
      buf.writeln(letter.body.trim());
      buf.writeln();
    }
    if (letter.closing.trim().isNotEmpty) buf.writeln(letter.closing.trim());
    if (contact.fullName.trim().isNotEmpty) buf.writeln(contact.fullName.trim());
    return buf.toString().trim();
  }
}
