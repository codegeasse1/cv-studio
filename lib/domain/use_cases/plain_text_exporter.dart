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
    final fullName = doc.contact.visibleFullName.trim();
    if (fullName.isNotEmpty) {
      buf.writeln(fullName.toUpperCase());
    }
    final headline = doc.contact.visibleHeadline.trim();
    if (headline.isNotEmpty) {
      buf.writeln(headline);
    }
    final contacts = doc.contact.contactLineItems;
    if (contacts.isNotEmpty) {
      buf.writeln(contacts.join(' | '));
    }

    for (final meta in doc.sectionOrder) {
      if (!meta.visible) continue;
      final heading = doc.style.effectiveUppercaseHeadings ? meta.title.toUpperCase() : meta.title;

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
            final role = item.isVisible('role') ? item.role : '';
            final company = item.isVisible('company') ? item.company : '';
            final loc = item.isVisible('location') ? item.location : '';
            final range = item.isVisible('date')
                ? DateFormatter.formatRange(item.startDate, item.endDate, df, isCurrent: item.isCurrent)
                : '';
            final title = [role, company].where((s) => s.trim().isNotEmpty).join(' — ');
            final headerLine = [title, loc, range].where((s) => s.trim().isNotEmpty).join(' | ');
            if (headerLine.isNotEmpty) buf.writeln(headerLine);
            if (item.isVisible('bullets')) {
              for (final b in item.bullets) {
                if (b.trim().isNotEmpty) buf.writeln('• ${b.trim()}');
              }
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
            final inst = item.isVisible('institution') ? item.institution : '';
            final degreeLine = item.isVisible('degree')
                ? [item.degree, item.field].where((s) => s.trim().isNotEmpty).join(' in ')
                : '';
            final loc = item.isVisible('location') ? item.location : '';
            final range = item.isVisible('date')
                ? DateFormatter.formatRange(item.startDate, item.endDate, df)
                : '';
            final line = [inst, degreeLine, loc, range].where((s) => s.trim().isNotEmpty).join(' | ');
            if (line.isNotEmpty) buf.writeln(line);
            if (item.isVisible('gpa') && item.gpa.trim().isNotEmpty) {
              buf.writeln('GPA: ${item.gpa.trim()}');
            }
            if (item.isVisible('highlights')) {
              for (final h in item.highlights) {
                if (h.trim().isNotEmpty) buf.writeln('• ${h.trim()}');
              }
            }
          }
          break;

        case SectionType.skills:
          if (doc.skills.isEmpty) break;
          addBlank();
          buf.writeln(heading);
          buf.writeln('-' * heading.length);
          for (final g in doc.skills) {
            if (!g.isVisible('items')) continue;
            final items = g.items.where((s) => s.trim().isNotEmpty).join(', ');
            if (items.isEmpty) continue;
            if (g.isVisible('category') && g.category.trim().isNotEmpty) {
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
            final name = p.isVisible('name') ? p.name : '';
            final role = p.isVisible('role') ? p.role : '';
            final tech = p.isVisible('technologies') ? p.technologies : '';
            final link = p.isVisible('link') ? p.link : '';
            final range = p.isVisible('date') ? DateFormatter.formatRange(p.startDate, p.endDate, df) : '';
            final line = [name, role, tech, range, link].where((s) => s.trim().isNotEmpty).join(' | ');
            if (line.isNotEmpty) buf.writeln(line);
            if (p.isVisible('bullets')) {
              for (final b in p.bullets) {
                if (b.trim().isNotEmpty) buf.writeln('• ${b.trim()}');
              }
            }
          }
          break;

        case SectionType.certifications:
          if (doc.certifications.isEmpty) break;
          addBlank();
          buf.writeln(heading);
          buf.writeln('-' * heading.length);
          for (final c in doc.certifications) {
            final name = c.isVisible('name') ? c.name : '';
            final issuer = c.isVisible('issuer') ? c.issuer : '';
            final date = c.isVisible('date') ? DateFormatter.format(c.date, df) : '';
            final idPart = (c.isVisible('credentialId') && c.credentialId.trim().isNotEmpty)
                ? 'ID: ${c.credentialId.trim()}'
                : '';
            final line = [name, issuer, date, idPart].where((s) => s.trim().isNotEmpty).join(' | ');
            if (line.isNotEmpty) buf.writeln(line);
          }
          break;

        case SectionType.awards:
          if (doc.awards.isEmpty) break;
          addBlank();
          buf.writeln(heading);
          buf.writeln('-' * heading.length);
          for (final a in doc.awards) {
            final title = a.isVisible('title') ? a.title : '';
            final issuer = a.isVisible('issuer') ? a.issuer : '';
            final date = a.isVisible('date') ? DateFormatter.format(a.date, df) : '';
            final line = [title, issuer, date].where((s) => s.trim().isNotEmpty).join(' | ');
            if (line.isNotEmpty) buf.writeln(line);
            if (a.isVisible('description') && a.description.trim().isNotEmpty) {
              buf.writeln(a.description.trim());
            }
          }
          break;

        case SectionType.languages:
          if (doc.languages.isEmpty) break;
          addBlank();
          buf.writeln(heading);
          buf.writeln('-' * heading.length);
          buf.writeln(doc.languages
              .where((l) => l.name.trim().isNotEmpty)
              .map((l) => (l.isVisible('proficiency') && l.proficiency.trim().isNotEmpty)
                  ? '${l.name.trim()} (${l.proficiency.trim()})'
                  : l.name.trim())
              .join(', '));
          break;

        case SectionType.publications:
          if (doc.publications.isEmpty) break;
          addBlank();
          buf.writeln(heading);
          buf.writeln('-' * heading.length);
          for (final pub in doc.publications) {
            final title = pub.isVisible('title') ? pub.title : '';
            final publisher = pub.isVisible('publisher') ? pub.publisher : '';
            final date = pub.isVisible('date') ? DateFormatter.format(pub.date, df) : '';
            final link = pub.isVisible('link') ? pub.link : '';
            final line = [title, publisher, date, link].where((s) => s.trim().isNotEmpty).join(' | ');
            if (line.isNotEmpty) buf.writeln(line);
            if (pub.isVisible('summary') && pub.summary.trim().isNotEmpty) {
              buf.writeln(pub.summary.trim());
            }
          }
          break;

        case SectionType.volunteer:
          if (doc.volunteer.isEmpty) break;
          addBlank();
          buf.writeln(heading);
          buf.writeln('-' * heading.length);
          for (final v in doc.volunteer) {
            final role = v.isVisible('role') ? v.role : '';
            final org = v.isVisible('organization') ? v.organization : '';
            final loc = v.isVisible('location') ? v.location : '';
            final range = v.isVisible('date') ? DateFormatter.formatRange(v.startDate, v.endDate, df) : '';
            final line = [role, org, loc, range].where((s) => s.trim().isNotEmpty).join(' | ');
            if (line.isNotEmpty) buf.writeln(line);
            if (v.isVisible('bullets')) {
              for (final b in v.bullets) {
                if (b.trim().isNotEmpty) buf.writeln('• ${b.trim()}');
              }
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
            final h = it.isVisible('heading') ? it.heading : '';
            final sh = it.isVisible('subheading') ? it.subheading : '';
            final d = it.isVisible('date') ? DateFormatter.format(it.date, df) : '';
            final line = [h, sh, d].where((s) => s.trim().isNotEmpty).join(' | ');
            if (line.isNotEmpty) buf.writeln(line);
            if (it.isVisible('bullets')) {
              for (final b in it.bullets) {
                if (b.trim().isNotEmpty) buf.writeln('• ${b.trim()}');
              }
            }
          }
          break;
      }
    }

    return buf.toString().trim();
  }

  static String exportCoverLetter(CoverLetterDocument letter, ContactInfo contact) {
    final buf = StringBuffer();
    if (contact.visibleFullName.trim().isNotEmpty) buf.writeln(contact.visibleFullName.trim());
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
    if (contact.visibleFullName.trim().isNotEmpty) buf.writeln(contact.visibleFullName.trim());
    return buf.toString().trim();
  }
}
