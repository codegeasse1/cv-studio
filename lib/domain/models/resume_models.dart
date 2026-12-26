enum SectionType {
  summary,
  experience,
  education,
  skills,
  projects,
  certifications,
  awards,
  languages,
  publications,
  volunteer,
  custom,
}

extension SectionTypeX on SectionType {
  String get defaultTitle {
    switch (this) {
      case SectionType.summary:
        return 'Professional Summary';
      case SectionType.experience:
        return 'Work Experience';
      case SectionType.education:
        return 'Education';
      case SectionType.skills:
        return 'Skills';
      case SectionType.projects:
        return 'Projects';
      case SectionType.certifications:
        return 'Certifications';
      case SectionType.awards:
        return 'Awards & Honors';
      case SectionType.languages:
        return 'Languages';
      case SectionType.publications:
        return 'Publications';
      case SectionType.volunteer:
        return 'Volunteer Experience';
      case SectionType.custom:
        return 'Custom Section';
    }
  }

  static SectionType fromName(String? value) {
    for (final t in SectionType.values) {
      if (t.name == value) return t;
    }
    return SectionType.custom;
  }
}

enum ResumeFontFamily {
  sans,
  calibri,
  arial,
  verdana,
  trebuchet,
  inter,
  serif,
  georgia,
  garamond,
  cambria,
  pairedSerifSans,
  mono,
}

extension ResumeFontFamilyX on ResumeFontFamily {
  String get label {
    switch (this) {
      case ResumeFontFamily.sans:
        return 'ATS Friendly · Helvetica (Clean Sans)';
      case ResumeFontFamily.calibri:
        return 'ATS Friendly · Calibri (Modern Sans)';
      case ResumeFontFamily.arial:
        return 'ATS Friendly · Arial (Classic Sans)';
      case ResumeFontFamily.verdana:
        return 'ATS Friendly · Verdana (Wide Readable)';
      case ResumeFontFamily.trebuchet:
        return 'ATS Friendly · Trebuchet MS (Crisp Sans)';
      case ResumeFontFamily.inter:
        return 'ATS Friendly · Inter / Swiss Sans';
      case ResumeFontFamily.serif:
        return 'ATS Friendly · Times New Roman (Academic)';
      case ResumeFontFamily.georgia:
        return 'ATS Friendly · Georgia (Executive Serif)';
      case ResumeFontFamily.garamond:
        return 'ATS Friendly · Garamond (Editorial Serif)';
      case ResumeFontFamily.cambria:
        return 'ATS Friendly · Cambria (Corporate Serif)';
      case ResumeFontFamily.pairedSerifSans:
        return 'ATS Friendly · Serif Headings + Sans Body';
      case ResumeFontFamily.mono:
        return 'ATS Friendly · Courier New (Tech Mono)';
    }
  }

  String get docxFontName {
    switch (this) {
      case ResumeFontFamily.sans:
        return 'Helvetica';
      case ResumeFontFamily.calibri:
        return 'Calibri';
      case ResumeFontFamily.arial:
        return 'Arial';
      case ResumeFontFamily.verdana:
        return 'Verdana';
      case ResumeFontFamily.trebuchet:
        return 'Trebuchet MS';
      case ResumeFontFamily.inter:
        return 'Inter';
      case ResumeFontFamily.serif:
        return 'Times New Roman';
      case ResumeFontFamily.georgia:
        return 'Georgia';
      case ResumeFontFamily.garamond:
        return 'Garamond';
      case ResumeFontFamily.cambria:
        return 'Cambria';
      case ResumeFontFamily.pairedSerifSans:
        return 'Calibri';
      case ResumeFontFamily.mono:
        return 'Courier New';
    }
  }

  String get docxHeadingFontName =>
      this == ResumeFontFamily.pairedSerifSans ? 'Georgia' : docxFontName;

  static ResumeFontFamily fromName(String? value) {
    for (final f in ResumeFontFamily.values) {
      if (f.name == value) return f;
    }
    return ResumeFontFamily.sans;
  }
}

enum ResumePaperSize { a4, letter }

extension ResumePaperSizeX on ResumePaperSize {
  String get label => this == ResumePaperSize.a4 ? 'A4 (210 × 297 mm)' : 'US Letter (8.5 × 11 in)';
  String get shortLabel => this == ResumePaperSize.a4 ? 'A4' : 'Letter';

  static ResumePaperSize fromName(String? value) {
    return value == ResumePaperSize.letter.name ? ResumePaperSize.letter : ResumePaperSize.a4;
  }
}

enum ResumeDateFormat { shortMonthYear, numericSlash, fullMonthYear, yearOnly }

extension ResumeDateFormatX on ResumeDateFormat {
  String get label {
    switch (this) {
      case ResumeDateFormat.shortMonthYear:
        return 'Jan 2024';
      case ResumeDateFormat.numericSlash:
        return '01/2024';
      case ResumeDateFormat.fullMonthYear:
        return 'January 2024';
      case ResumeDateFormat.yearOnly:
        return '2024';
    }
  }

  static ResumeDateFormat fromName(String? value) {
    for (final f in ResumeDateFormat.values) {
      if (f.name == value) return f;
    }
    return ResumeDateFormat.shortMonthYear;
  }
}

/// Shared helper for per-field hide/show toggles across every resume model.
class FieldVisibility {
  static bool isVisible(List<String> hiddenFields, String key) => !hiddenFields.contains(key);

  static List<String> toggle(List<String> hiddenFields, String key) {
    final next = [...hiddenFields];
    if (next.contains(key)) {
      next.remove(key);
    } else {
      next.add(key);
    }
    return next;
  }

  static List<String> parse(dynamic raw) {
    if (raw is List) return raw.map((e) => e.toString()).toList();
    return const [];
  }
}

class ContactInfo {
  final String fullName;
  final String headline;
  final String email;
  final String phone;
  final String location;
  final String website;
  final String linkedin;
  final String github;
  final String extraLink;
  final List<String> hiddenFields;

  const ContactInfo({
    this.fullName = '',
    this.headline = '',
    this.email = '',
    this.phone = '',
    this.location = '',
    this.website = '',
    this.linkedin = '',
    this.github = '',
    this.extraLink = '',
    this.hiddenFields = const [],
  });

  bool isVisible(String field) => FieldVisibility.isVisible(hiddenFields, field);

  String get visibleFullName => isVisible('fullName') ? fullName : '';
  String get visibleHeadline => isVisible('headline') ? headline : '';

  ContactInfo copyWith({
    String? fullName,
    String? headline,
    String? email,
    String? phone,
    String? location,
    String? website,
    String? linkedin,
    String? github,
    String? extraLink,
    List<String>? hiddenFields,
  }) {
    return ContactInfo(
      fullName: fullName ?? this.fullName,
      headline: headline ?? this.headline,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      website: website ?? this.website,
      linkedin: linkedin ?? this.linkedin,
      github: github ?? this.github,
      extraLink: extraLink ?? this.extraLink,
      hiddenFields: hiddenFields ?? this.hiddenFields,
    );
  }

  ContactInfo toggleField(String field) =>
      copyWith(hiddenFields: FieldVisibility.toggle(hiddenFields, field));

  List<String> get contactLineItems => [
        if (isVisible('email')) email,
        if (isVisible('phone')) phone,
        if (isVisible('location')) location,
        if (isVisible('linkedin')) linkedin,
        if (isVisible('github')) github,
        if (isVisible('website')) website,
        if (isVisible('extraLink')) extraLink,
      ].where((s) => s.trim().isNotEmpty).toList();

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'headline': headline,
        'email': email,
        'phone': phone,
        'location': location,
        'website': website,
        'linkedin': linkedin,
        'github': github,
        'extraLink': extraLink,
        'hiddenFields': hiddenFields,
      };

  factory ContactInfo.fromJson(Map<String, dynamic> json) => ContactInfo(
        fullName: json['fullName'] as String? ?? '',
        headline: json['headline'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        location: json['location'] as String? ?? '',
        website: json['website'] as String? ?? '',
        linkedin: json['linkedin'] as String? ?? '',
        github: json['github'] as String? ?? '',
        extraLink: json['extraLink'] as String? ?? '',
        hiddenFields: FieldVisibility.parse(json['hiddenFields']),
      );
}

class ExperienceItem {
  final String id;
  final String company;
  final String role;
  final String location;
  final String startDate;
  final String endDate;
  final bool isCurrent;
  final List<String> bullets;
  final List<String> hiddenFields;

  const ExperienceItem({
    required this.id,
    this.company = '',
    this.role = '',
    this.location = '',
    this.startDate = '',
    this.endDate = '',
    this.isCurrent = false,
    this.bullets = const [],
    this.hiddenFields = const [],
  });

  bool isVisible(String field) => FieldVisibility.isVisible(hiddenFields, field);

  ExperienceItem copyWith({
    String? id,
    String? company,
    String? role,
    String? location,
    String? startDate,
    String? endDate,
    bool? isCurrent,
    List<String>? bullets,
    List<String>? hiddenFields,
  }) {
    return ExperienceItem(
      id: id ?? this.id,
      company: company ?? this.company,
      role: role ?? this.role,
      location: location ?? this.location,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isCurrent: isCurrent ?? this.isCurrent,
      bullets: bullets ?? this.bullets,
      hiddenFields: hiddenFields ?? this.hiddenFields,
    );
  }

  ExperienceItem toggleField(String field) =>
      copyWith(hiddenFields: FieldVisibility.toggle(hiddenFields, field));

  Map<String, dynamic> toJson() => {
        'id': id,
        'company': company,
        'role': role,
        'location': location,
        'startDate': startDate,
        'endDate': endDate,
        'isCurrent': isCurrent,
        'bullets': bullets,
        'hiddenFields': hiddenFields,
      };

  factory ExperienceItem.fromJson(Map<String, dynamic> json) => ExperienceItem(
        id: json['id'] as String? ?? '',
        company: json['company'] as String? ?? '',
        role: json['role'] as String? ?? '',
        location: json['location'] as String? ?? '',
        startDate: json['startDate'] as String? ?? '',
        endDate: json['endDate'] as String? ?? '',
        isCurrent: json['isCurrent'] as bool? ?? false,
        bullets: (json['bullets'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
        hiddenFields: FieldVisibility.parse(json['hiddenFields']),
      );
}

class EducationItem {
  final String id;
  final String institution;
  final String degree;
  final String field;
  final String location;
  final String startDate;
  final String endDate;
  final String gpa;
  final List<String> highlights;
  final List<String> hiddenFields;

  const EducationItem({
    required this.id,
    this.institution = '',
    this.degree = '',
    this.field = '',
    this.location = '',
    this.startDate = '',
    this.endDate = '',
    this.gpa = '',
    this.highlights = const [],
    this.hiddenFields = const [],
  });

  bool isVisible(String f) => FieldVisibility.isVisible(hiddenFields, f);

  EducationItem copyWith({
    String? id,
    String? institution,
    String? degree,
    String? field,
    String? location,
    String? startDate,
    String? endDate,
    String? gpa,
    List<String>? highlights,
    List<String>? hiddenFields,
  }) {
    return EducationItem(
      id: id ?? this.id,
      institution: institution ?? this.institution,
      degree: degree ?? this.degree,
      field: field ?? this.field,
      location: location ?? this.location,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      gpa: gpa ?? this.gpa,
      highlights: highlights ?? this.highlights,
      hiddenFields: hiddenFields ?? this.hiddenFields,
    );
  }

  EducationItem toggleField(String f) =>
      copyWith(hiddenFields: FieldVisibility.toggle(hiddenFields, f));

  Map<String, dynamic> toJson() => {
        'id': id,
        'institution': institution,
        'degree': degree,
        'field': field,
        'location': location,
        'startDate': startDate,
        'endDate': endDate,
        'gpa': gpa,
        'highlights': highlights,
        'hiddenFields': hiddenFields,
      };

  factory EducationItem.fromJson(Map<String, dynamic> json) => EducationItem(
        id: json['id'] as String? ?? '',
        institution: json['institution'] as String? ?? '',
        degree: json['degree'] as String? ?? '',
        field: json['field'] as String? ?? '',
        location: json['location'] as String? ?? '',
        startDate: json['startDate'] as String? ?? '',
        endDate: json['endDate'] as String? ?? '',
        gpa: json['gpa'] as String? ?? '',
        highlights: (json['highlights'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
        hiddenFields: FieldVisibility.parse(json['hiddenFields']),
      );
}

class SkillGroup {
  final String id;
  final String category;
  final List<String> items;
  final List<String> hiddenFields;

  const SkillGroup({
    required this.id,
    this.category = '',
    this.items = const [],
    this.hiddenFields = const [],
  });

  bool isVisible(String field) => FieldVisibility.isVisible(hiddenFields, field);

  SkillGroup copyWith({
    String? id,
    String? category,
    List<String>? items,
    List<String>? hiddenFields,
  }) =>
      SkillGroup(
        id: id ?? this.id,
        category: category ?? this.category,
        items: items ?? this.items,
        hiddenFields: hiddenFields ?? this.hiddenFields,
      );

  SkillGroup toggleField(String field) =>
      copyWith(hiddenFields: FieldVisibility.toggle(hiddenFields, field));

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'items': items,
        'hiddenFields': hiddenFields,
      };

  factory SkillGroup.fromJson(Map<String, dynamic> json) => SkillGroup(
        id: json['id'] as String? ?? '',
        category: json['category'] as String? ?? '',
        items: (json['items'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
        hiddenFields: FieldVisibility.parse(json['hiddenFields']),
      );
}

class ProjectItem {
  final String id;
  final String name;
  final String role;
  final String technologies;
  final String link;
  final String startDate;
  final String endDate;
  final List<String> bullets;
  final List<String> hiddenFields;

  const ProjectItem({
    required this.id,
    this.name = '',
    this.role = '',
    this.technologies = '',
    this.link = '',
    this.startDate = '',
    this.endDate = '',
    this.bullets = const [],
    this.hiddenFields = const [],
  });

  bool isVisible(String field) => FieldVisibility.isVisible(hiddenFields, field);

  ProjectItem copyWith({
    String? id,
    String? name,
    String? role,
    String? technologies,
    String? link,
    String? startDate,
    String? endDate,
    List<String>? bullets,
    List<String>? hiddenFields,
  }) =>
      ProjectItem(
        id: id ?? this.id,
        name: name ?? this.name,
        role: role ?? this.role,
        technologies: technologies ?? this.technologies,
        link: link ?? this.link,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        bullets: bullets ?? this.bullets,
        hiddenFields: hiddenFields ?? this.hiddenFields,
      );

  ProjectItem toggleField(String field) =>
      copyWith(hiddenFields: FieldVisibility.toggle(hiddenFields, field));

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'technologies': technologies,
        'link': link,
        'startDate': startDate,
        'endDate': endDate,
        'bullets': bullets,
        'hiddenFields': hiddenFields,
      };

  factory ProjectItem.fromJson(Map<String, dynamic> json) => ProjectItem(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        role: json['role'] as String? ?? '',
        technologies: json['technologies'] as String? ?? '',
        link: json['link'] as String? ?? '',
        startDate: json['startDate'] as String? ?? '',
        endDate: json['endDate'] as String? ?? '',
        bullets: (json['bullets'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
        hiddenFields: FieldVisibility.parse(json['hiddenFields']),
      );
}

class CertificationItem {
  final String id;
  final String name;
  final String issuer;
  final String date;
  final String credentialId;
  final String link;
  final List<String> hiddenFields;

  const CertificationItem({
    required this.id,
    this.name = '',
    this.issuer = '',
    this.date = '',
    this.credentialId = '',
    this.link = '',
    this.hiddenFields = const [],
  });

  bool isVisible(String field) => FieldVisibility.isVisible(hiddenFields, field);

  CertificationItem copyWith({
    String? id,
    String? name,
    String? issuer,
    String? date,
    String? credentialId,
    String? link,
    List<String>? hiddenFields,
  }) =>
      CertificationItem(
        id: id ?? this.id,
        name: name ?? this.name,
        issuer: issuer ?? this.issuer,
        date: date ?? this.date,
        credentialId: credentialId ?? this.credentialId,
        link: link ?? this.link,
        hiddenFields: hiddenFields ?? this.hiddenFields,
      );

  CertificationItem toggleField(String field) =>
      copyWith(hiddenFields: FieldVisibility.toggle(hiddenFields, field));

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'issuer': issuer,
        'date': date,
        'credentialId': credentialId,
        'link': link,
        'hiddenFields': hiddenFields,
      };

  factory CertificationItem.fromJson(Map<String, dynamic> json) => CertificationItem(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        issuer: json['issuer'] as String? ?? '',
        date: json['date'] as String? ?? '',
        credentialId: json['credentialId'] as String? ?? '',
        link: json['link'] as String? ?? '',
        hiddenFields: FieldVisibility.parse(json['hiddenFields']),
      );
}

class AwardItem {
  final String id;
  final String title;
  final String issuer;
  final String date;
  final String description;
  final List<String> hiddenFields;

  const AwardItem({
    required this.id,
    this.title = '',
    this.issuer = '',
    this.date = '',
    this.description = '',
    this.hiddenFields = const [],
  });

  bool isVisible(String field) => FieldVisibility.isVisible(hiddenFields, field);

  AwardItem copyWith({
    String? id,
    String? title,
    String? issuer,
    String? date,
    String? description,
    List<String>? hiddenFields,
  }) =>
      AwardItem(
        id: id ?? this.id,
        title: title ?? this.title,
        issuer: issuer ?? this.issuer,
        date: date ?? this.date,
        description: description ?? this.description,
        hiddenFields: hiddenFields ?? this.hiddenFields,
      );

  AwardItem toggleField(String field) =>
      copyWith(hiddenFields: FieldVisibility.toggle(hiddenFields, field));

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'issuer': issuer,
        'date': date,
        'description': description,
        'hiddenFields': hiddenFields,
      };

  factory AwardItem.fromJson(Map<String, dynamic> json) => AwardItem(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        issuer: json['issuer'] as String? ?? '',
        date: json['date'] as String? ?? '',
        description: json['description'] as String? ?? '',
        hiddenFields: FieldVisibility.parse(json['hiddenFields']),
      );
}

class LanguageItem {
  final String id;
  final String name;
  final String proficiency;
  final List<String> hiddenFields;

  const LanguageItem({
    required this.id,
    this.name = '',
    this.proficiency = 'Fluent',
    this.hiddenFields = const [],
  });

  bool isVisible(String field) => FieldVisibility.isVisible(hiddenFields, field);

  LanguageItem copyWith({
    String? id,
    String? name,
    String? proficiency,
    List<String>? hiddenFields,
  }) =>
      LanguageItem(
        id: id ?? this.id,
        name: name ?? this.name,
        proficiency: proficiency ?? this.proficiency,
        hiddenFields: hiddenFields ?? this.hiddenFields,
      );

  LanguageItem toggleField(String field) =>
      copyWith(hiddenFields: FieldVisibility.toggle(hiddenFields, field));

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'proficiency': proficiency,
        'hiddenFields': hiddenFields,
      };

  factory LanguageItem.fromJson(Map<String, dynamic> json) => LanguageItem(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        proficiency: json['proficiency'] as String? ?? 'Fluent',
        hiddenFields: FieldVisibility.parse(json['hiddenFields']),
      );
}

class PublicationItem {
  final String id;
  final String title;
  final String publisher;
  final String date;
  final String link;
  final String summary;
  final List<String> hiddenFields;

  const PublicationItem({
    required this.id,
    this.title = '',
    this.publisher = '',
    this.date = '',
    this.link = '',
    this.summary = '',
    this.hiddenFields = const [],
  });

  bool isVisible(String field) => FieldVisibility.isVisible(hiddenFields, field);

  PublicationItem copyWith({
    String? id,
    String? title,
    String? publisher,
    String? date,
    String? link,
    String? summary,
    List<String>? hiddenFields,
  }) =>
      PublicationItem(
        id: id ?? this.id,
        title: title ?? this.title,
        publisher: publisher ?? this.publisher,
        date: date ?? this.date,
        link: link ?? this.link,
        summary: summary ?? this.summary,
        hiddenFields: hiddenFields ?? this.hiddenFields,
      );

  PublicationItem toggleField(String field) =>
      copyWith(hiddenFields: FieldVisibility.toggle(hiddenFields, field));

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'publisher': publisher,
        'date': date,
        'link': link,
        'summary': summary,
        'hiddenFields': hiddenFields,
      };

  factory PublicationItem.fromJson(Map<String, dynamic> json) => PublicationItem(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        publisher: json['publisher'] as String? ?? '',
        date: json['date'] as String? ?? '',
        link: json['link'] as String? ?? '',
        summary: json['summary'] as String? ?? '',
        hiddenFields: FieldVisibility.parse(json['hiddenFields']),
      );
}

class VolunteerItem {
  final String id;
  final String organization;
  final String role;
  final String location;
  final String startDate;
  final String endDate;
  final List<String> bullets;
  final List<String> hiddenFields;

  const VolunteerItem({
    required this.id,
    this.organization = '',
    this.role = '',
    this.location = '',
    this.startDate = '',
    this.endDate = '',
    this.bullets = const [],
    this.hiddenFields = const [],
  });

  bool isVisible(String field) => FieldVisibility.isVisible(hiddenFields, field);

  VolunteerItem copyWith({
    String? id,
    String? organization,
    String? role,
    String? location,
    String? startDate,
    String? endDate,
    List<String>? bullets,
    List<String>? hiddenFields,
  }) =>
      VolunteerItem(
        id: id ?? this.id,
        organization: organization ?? this.organization,
        role: role ?? this.role,
        location: location ?? this.location,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        bullets: bullets ?? this.bullets,
        hiddenFields: hiddenFields ?? this.hiddenFields,
      );

  VolunteerItem toggleField(String field) =>
      copyWith(hiddenFields: FieldVisibility.toggle(hiddenFields, field));

  Map<String, dynamic> toJson() => {
        'id': id,
        'organization': organization,
        'role': role,
        'location': location,
        'startDate': startDate,
        'endDate': endDate,
        'bullets': bullets,
        'hiddenFields': hiddenFields,
      };

  factory VolunteerItem.fromJson(Map<String, dynamic> json) => VolunteerItem(
        id: json['id'] as String? ?? '',
        organization: json['organization'] as String? ?? '',
        role: json['role'] as String? ?? '',
        location: json['location'] as String? ?? '',
        startDate: json['startDate'] as String? ?? '',
        endDate: json['endDate'] as String? ?? '',
        bullets: (json['bullets'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
        hiddenFields: FieldVisibility.parse(json['hiddenFields']),
      );
}

class CustomSectionItem {
  final String id;
  final String heading;
  final String subheading;
  final String date;
  final List<String> bullets;
  final List<String> hiddenFields;

  const CustomSectionItem({
    required this.id,
    this.heading = '',
    this.subheading = '',
    this.date = '',
    this.bullets = const [],
    this.hiddenFields = const [],
  });

  bool isVisible(String field) => FieldVisibility.isVisible(hiddenFields, field);

  CustomSectionItem copyWith({
    String? id,
    String? heading,
    String? subheading,
    String? date,
    List<String>? bullets,
    List<String>? hiddenFields,
  }) =>
      CustomSectionItem(
        id: id ?? this.id,
        heading: heading ?? this.heading,
        subheading: subheading ?? this.subheading,
        date: date ?? this.date,
        bullets: bullets ?? this.bullets,
        hiddenFields: hiddenFields ?? this.hiddenFields,
      );

  CustomSectionItem toggleField(String field) =>
      copyWith(hiddenFields: FieldVisibility.toggle(hiddenFields, field));

  Map<String, dynamic> toJson() => {
        'id': id,
        'heading': heading,
        'subheading': subheading,
        'date': date,
        'bullets': bullets,
        'hiddenFields': hiddenFields,
      };

  factory CustomSectionItem.fromJson(Map<String, dynamic> json) => CustomSectionItem(
        id: json['id'] as String? ?? '',
        heading: json['heading'] as String? ?? '',
        subheading: json['subheading'] as String? ?? '',
        date: json['date'] as String? ?? '',
        bullets: (json['bullets'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
        hiddenFields: FieldVisibility.parse(json['hiddenFields']),
      );
}

class CustomSection {
  final String id;
  final String title;
  final List<CustomSectionItem> items;

  const CustomSection({
    required this.id,
    this.title = 'Additional Information',
    this.items = const [],
  });

  CustomSection copyWith({String? id, String? title, List<CustomSectionItem>? items}) => CustomSection(
        id: id ?? this.id,
        title: title ?? this.title,
        items: items ?? this.items,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'items': items.map((e) => e.toJson()).toList(),
      };

  factory CustomSection.fromJson(Map<String, dynamic> json) => CustomSection(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? 'Additional Information',
        items: (json['items'] as List<dynamic>? ?? [])
            .map((e) => CustomSectionItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class ResumeSectionMeta {
  final String id;
  final SectionType type;
  final String title;
  final bool visible;

  const ResumeSectionMeta({
    required this.id,
    required this.type,
    required this.title,
    this.visible = true,
  });

  ResumeSectionMeta copyWith({String? id, SectionType? type, String? title, bool? visible}) =>
      ResumeSectionMeta(
        id: id ?? this.id,
        type: type ?? this.type,
        title: title ?? this.title,
        visible: visible ?? this.visible,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'visible': visible,
      };

  factory ResumeSectionMeta.fromJson(Map<String, dynamic> json) {
    final type = SectionTypeX.fromName(json['type'] as String?);
    return ResumeSectionMeta(
      id: json['id'] as String? ?? type.name,
      type: type,
      title: json['title'] as String? ?? type.defaultTitle,
      visible: json['visible'] as bool? ?? true,
    );
  }
}

class ResumeStyle {
  final String templateId;
  final ResumeFontFamily fontFamily;
  final double baseFontSize;
  final double lineHeight;
  final double marginHorizontal;
  final double marginVertical;
  final double sectionSpacing;
  final int accentColorValue;
  final int? nameColorValue;
  final int? headingColorValue;
  final int? subheadingColorValue;
  final int? bodyColorValue;
  final bool? boldHeadings;
  final bool? boldSubheadings;
  final bool? italicSubheadings;
  final bool? boldBodyText;
  final double headingSizeOffset;
  final double subheadingSizeOffset;
  final bool? showDividers;
  final double dividerThickness;
  final ResumePaperSize paperSize;
  final ResumeDateFormat dateFormat;
  final bool? uppercaseHeadings;

  const ResumeStyle({
    this.templateId = 'modernMinimal',
    this.fontFamily = ResumeFontFamily.sans,
    this.baseFontSize = 9.5,
    this.lineHeight = 1.32,
    this.marginHorizontal = 36,
    this.marginVertical = 32,
    this.sectionSpacing = 12,
    this.accentColorValue = 0xFF1E3A8A,
    this.nameColorValue,
    this.headingColorValue,
    this.subheadingColorValue,
    this.bodyColorValue,
    this.boldHeadings,
    this.boldSubheadings,
    this.italicSubheadings,
    this.boldBodyText,
    this.headingSizeOffset = 0.6,
    this.subheadingSizeOffset = 0.2,
    this.showDividers,
    this.dividerThickness = 0.8,
    this.paperSize = ResumePaperSize.a4,
    this.dateFormat = ResumeDateFormat.shortMonthYear,
    this.uppercaseHeadings,
  });

  // Effective resolved values (null = Default template behavior)
  bool get effectiveBoldHeadings => boldHeadings ?? true;
  bool get effectiveBoldSubheadings => boldSubheadings ?? true;
  bool get effectiveItalicSubheadings => italicSubheadings ?? true;
  bool get effectiveBoldBodyText => boldBodyText ?? false;
  bool get effectiveShowDividers => showDividers ?? true;
  bool get effectiveUppercaseHeadings => uppercaseHeadings ?? true;

  bool get hasStyleOverrides =>
      boldHeadings != null ||
      boldSubheadings != null ||
      italicSubheadings != null ||
      boldBodyText != null ||
      showDividers != null ||
      uppercaseHeadings != null ||
      headingSizeOffset != 0.6 ||
      subheadingSizeOffset != 0.2 ||
      dividerThickness != 0.8;

  ResumeStyle resetStylesToDefault() => copyWith(
        clearBoldHeadings: true,
        clearBoldSubheadings: true,
        clearItalicSubheadings: true,
        clearBoldBodyText: true,
        clearShowDividers: true,
        clearUppercaseHeadings: true,
        headingSizeOffset: 0.6,
        subheadingSizeOffset: 0.2,
        dividerThickness: 0.8,
      );

  ResumeStyle copyWith({
    String? templateId,
    ResumeFontFamily? fontFamily,
    double? baseFontSize,
    double? lineHeight,
    double? marginHorizontal,
    double? marginVertical,
    double? sectionSpacing,
    int? accentColorValue,
    int? nameColorValue,
    bool clearNameColor = false,
    int? headingColorValue,
    bool clearHeadingColor = false,
    int? subheadingColorValue,
    bool clearSubheadingColor = false,
    int? bodyColorValue,
    bool clearBodyColor = false,
    bool? boldHeadings,
    bool clearBoldHeadings = false,
    bool? boldSubheadings,
    bool clearBoldSubheadings = false,
    bool? italicSubheadings,
    bool clearItalicSubheadings = false,
    bool? boldBodyText,
    bool clearBoldBodyText = false,
    double? headingSizeOffset,
    double? subheadingSizeOffset,
    bool? showDividers,
    bool clearShowDividers = false,
    double? dividerThickness,
    ResumePaperSize? paperSize,
    ResumeDateFormat? dateFormat,
    bool? uppercaseHeadings,
    bool clearUppercaseHeadings = false,
  }) {
    return ResumeStyle(
      templateId: templateId ?? this.templateId,
      fontFamily: fontFamily ?? this.fontFamily,
      baseFontSize: baseFontSize ?? this.baseFontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      marginHorizontal: marginHorizontal ?? this.marginHorizontal,
      marginVertical: marginVertical ?? this.marginVertical,
      sectionSpacing: sectionSpacing ?? this.sectionSpacing,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      nameColorValue: clearNameColor ? null : (nameColorValue ?? this.nameColorValue),
      headingColorValue: clearHeadingColor ? null : (headingColorValue ?? this.headingColorValue),
      subheadingColorValue: clearSubheadingColor ? null : (subheadingColorValue ?? this.subheadingColorValue),
      bodyColorValue: clearBodyColor ? null : (bodyColorValue ?? this.bodyColorValue),
      boldHeadings: clearBoldHeadings ? null : (boldHeadings ?? this.boldHeadings),
      boldSubheadings: clearBoldSubheadings ? null : (boldSubheadings ?? this.boldSubheadings),
      italicSubheadings: clearItalicSubheadings ? null : (italicSubheadings ?? this.italicSubheadings),
      boldBodyText: clearBoldBodyText ? null : (boldBodyText ?? this.boldBodyText),
      headingSizeOffset: headingSizeOffset ?? this.headingSizeOffset,
      subheadingSizeOffset: subheadingSizeOffset ?? this.subheadingSizeOffset,
      showDividers: clearShowDividers ? null : (showDividers ?? this.showDividers),
      dividerThickness: dividerThickness ?? this.dividerThickness,
      paperSize: paperSize ?? this.paperSize,
      dateFormat: dateFormat ?? this.dateFormat,
      uppercaseHeadings: clearUppercaseHeadings ? null : (uppercaseHeadings ?? this.uppercaseHeadings),
    );
  }

  Map<String, dynamic> toJson() => {
        'templateId': templateId,
        'fontFamily': fontFamily.name,
        'baseFontSize': baseFontSize,
        'lineHeight': lineHeight,
        'marginHorizontal': marginHorizontal,
        'marginVertical': marginVertical,
        'sectionSpacing': sectionSpacing,
        'accentColorValue': accentColorValue,
        'nameColorValue': nameColorValue,
        'headingColorValue': headingColorValue,
        'subheadingColorValue': subheadingColorValue,
        'bodyColorValue': bodyColorValue,
        'boldHeadings': boldHeadings,
        'boldSubheadings': boldSubheadings,
        'italicSubheadings': italicSubheadings,
        'boldBodyText': boldBodyText,
        'headingSizeOffset': headingSizeOffset,
        'subheadingSizeOffset': subheadingSizeOffset,
        'showDividers': showDividers,
        'dividerThickness': dividerThickness,
        'paperSize': paperSize.name,
        'dateFormat': dateFormat.name,
        'uppercaseHeadings': uppercaseHeadings,
      };

  factory ResumeStyle.fromJson(Map<String, dynamic> json) => ResumeStyle(
        templateId: json['templateId'] as String? ?? 'modernMinimal',
        fontFamily: ResumeFontFamilyX.fromName(json['fontFamily'] as String?),
        baseFontSize: (json['baseFontSize'] as num?)?.toDouble() ?? 9.5,
        lineHeight: (json['lineHeight'] as num?)?.toDouble() ?? 1.32,
        marginHorizontal: (json['marginHorizontal'] as num?)?.toDouble() ?? 36,
        marginVertical: (json['marginVertical'] as num?)?.toDouble() ?? 32,
        sectionSpacing: (json['sectionSpacing'] as num?)?.toDouble() ?? 12,
        accentColorValue: json['accentColorValue'] as int? ?? 0xFF1E3A8A,
        nameColorValue: json['nameColorValue'] as int?,
        headingColorValue: json['headingColorValue'] as int?,
        subheadingColorValue: json['subheadingColorValue'] as int?,
        bodyColorValue: json['bodyColorValue'] as int?,
        boldHeadings: json['boldHeadings'] as bool?,
        boldSubheadings: json['boldSubheadings'] as bool?,
        italicSubheadings: json['italicSubheadings'] as bool?,
        boldBodyText: json['boldBodyText'] as bool?,
        headingSizeOffset: (json['headingSizeOffset'] as num?)?.toDouble() ?? 0.6,
        subheadingSizeOffset: (json['subheadingSizeOffset'] as num?)?.toDouble() ?? 0.2,
        showDividers: json['showDividers'] as bool?,
        dividerThickness: (json['dividerThickness'] as num?)?.toDouble() ?? 0.8,
        paperSize: ResumePaperSizeX.fromName(json['paperSize'] as String?),
        dateFormat: ResumeDateFormatX.fromName(json['dateFormat'] as String?),
        uppercaseHeadings: json['uppercaseHeadings'] as bool?,
      );
}

List<ResumeSectionMeta> defaultSectionOrder() => [
      ResumeSectionMeta(id: 'summary', type: SectionType.summary, title: 'Professional Summary'),
      ResumeSectionMeta(id: 'experience', type: SectionType.experience, title: 'Work Experience'),
      ResumeSectionMeta(id: 'education', type: SectionType.education, title: 'Education'),
      ResumeSectionMeta(id: 'skills', type: SectionType.skills, title: 'Skills'),
      ResumeSectionMeta(id: 'projects', type: SectionType.projects, title: 'Projects'),
      ResumeSectionMeta(id: 'certifications', type: SectionType.certifications, title: 'Certifications'),
      ResumeSectionMeta(id: 'awards', type: SectionType.awards, title: 'Awards & Honors', visible: false),
      ResumeSectionMeta(id: 'languages', type: SectionType.languages, title: 'Languages'),
      ResumeSectionMeta(id: 'publications', type: SectionType.publications, title: 'Publications', visible: false),
      ResumeSectionMeta(id: 'volunteer', type: SectionType.volunteer, title: 'Volunteer Experience', visible: false),
    ];

class ResumeDocument {
  final String id;
  final String title;
  final DateTime updatedAt;
  final ContactInfo contact;
  final String summary;
  final List<ExperienceItem> experience;
  final List<EducationItem> education;
  final List<SkillGroup> skills;
  final List<ProjectItem> projects;
  final List<CertificationItem> certifications;
  final List<AwardItem> awards;
  final List<LanguageItem> languages;
  final List<PublicationItem> publications;
  final List<VolunteerItem> volunteer;
  final List<CustomSection> customSections;
  final List<ResumeSectionMeta> sectionOrder;
  final ResumeStyle style;

  const ResumeDocument({
    required this.id,
    required this.title,
    required this.updatedAt,
    this.contact = const ContactInfo(),
    this.summary = '',
    this.experience = const [],
    this.education = const [],
    this.skills = const [],
    this.projects = const [],
    this.certifications = const [],
    this.awards = const [],
    this.languages = const [],
    this.publications = const [],
    this.volunteer = const [],
    this.customSections = const [],
    required this.sectionOrder,
    this.style = const ResumeStyle(),
  });

  ResumeDocument copyWith({
    String? id,
    String? title,
    DateTime? updatedAt,
    ContactInfo? contact,
    String? summary,
    List<ExperienceItem>? experience,
    List<EducationItem>? education,
    List<SkillGroup>? skills,
    List<ProjectItem>? projects,
    List<CertificationItem>? certifications,
    List<AwardItem>? awards,
    List<LanguageItem>? languages,
    List<PublicationItem>? publications,
    List<VolunteerItem>? volunteer,
    List<CustomSection>? customSections,
    List<ResumeSectionMeta>? sectionOrder,
    ResumeStyle? style,
  }) {
    return ResumeDocument(
      id: id ?? this.id,
      title: title ?? this.title,
      updatedAt: updatedAt ?? this.updatedAt,
      contact: contact ?? this.contact,
      summary: summary ?? this.summary,
      experience: experience ?? this.experience,
      education: education ?? this.education,
      skills: skills ?? this.skills,
      projects: projects ?? this.projects,
      certifications: certifications ?? this.certifications,
      awards: awards ?? this.awards,
      languages: languages ?? this.languages,
      publications: publications ?? this.publications,
      volunteer: volunteer ?? this.volunteer,
      customSections: customSections ?? this.customSections,
      sectionOrder: sectionOrder ?? this.sectionOrder,
      style: style ?? this.style,
    );
  }

  CustomSection? findCustomSection(String sectionId) {
    for (final c in customSections) {
      if (c.id == sectionId) return c;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'schemaVersion': 2,
        'id': id,
        'title': title,
        'updatedAt': updatedAt.toIso8601String(),
        'contact': contact.toJson(),
        'summary': summary,
        'experience': experience.map((e) => e.toJson()).toList(),
        'education': education.map((e) => e.toJson()).toList(),
        'skills': skills.map((e) => e.toJson()).toList(),
        'projects': projects.map((e) => e.toJson()).toList(),
        'certifications': certifications.map((e) => e.toJson()).toList(),
        'awards': awards.map((e) => e.toJson()).toList(),
        'languages': languages.map((e) => e.toJson()).toList(),
        'publications': publications.map((e) => e.toJson()).toList(),
        'volunteer': volunteer.map((e) => e.toJson()).toList(),
        'customSections': customSections.map((e) => e.toJson()).toList(),
        'sectionOrder': sectionOrder.map((e) => e.toJson()).toList(),
        'style': style.toJson(),
      };

  factory ResumeDocument.fromJson(Map<String, dynamic> json) {
    final parsedOrder = (json['sectionOrder'] as List<dynamic>? ?? [])
        .map((e) => ResumeSectionMeta.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return ResumeDocument(
      id: json['id'] as String? ?? 'resume-1',
      title: json['title'] as String? ?? 'Untitled Resume',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
      contact: ContactInfo.fromJson(Map<String, dynamic>.from((json['contact'] as Map?) ?? {})),
      summary: json['summary'] as String? ?? '',
      experience: (json['experience'] as List<dynamic>? ?? [])
          .map((e) => ExperienceItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      education: (json['education'] as List<dynamic>? ?? [])
          .map((e) => EducationItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      skills: (json['skills'] as List<dynamic>? ?? [])
          .map((e) => SkillGroup.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      projects: (json['projects'] as List<dynamic>? ?? [])
          .map((e) => ProjectItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      certifications: (json['certifications'] as List<dynamic>? ?? [])
          .map((e) => CertificationItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      awards: (json['awards'] as List<dynamic>? ?? [])
          .map((e) => AwardItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      languages: (json['languages'] as List<dynamic>? ?? [])
          .map((e) => LanguageItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      publications: (json['publications'] as List<dynamic>? ?? [])
          .map((e) => PublicationItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      volunteer: (json['volunteer'] as List<dynamic>? ?? [])
          .map((e) => VolunteerItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      customSections: (json['customSections'] as List<dynamic>? ?? [])
          .map((e) => CustomSection.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      sectionOrder: parsedOrder.isEmpty ? defaultSectionOrder() : parsedOrder,
      style: ResumeStyle.fromJson(Map<String, dynamic>.from((json['style'] as Map?) ?? {})),
    );
  }
}
