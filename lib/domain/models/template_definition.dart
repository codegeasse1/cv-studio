import 'resume_models.dart';

enum TemplateCategory { all, singleColumn, twoColumn, modern, academic }

extension TemplateCategoryX on TemplateCategory {
  String get label {
    switch (this) {
      case TemplateCategory.all:
        return 'All (15)';
      case TemplateCategory.singleColumn:
        return 'Single-Column';
      case TemplateCategory.twoColumn:
        return 'Two-Column';
      case TemplateCategory.modern:
        return 'Modern';
      case TemplateCategory.academic:
        return 'Academic & Exec';
    }
  }
}

class TemplateDefinition {
  final String id;
  final String name;
  final String description;
  final String atsRating;
  final bool isTwoColumn;
  final List<TemplateCategory> categories;
  final ResumeFontFamily recommendedFont;
  final int defaultAccent;
  final double recommendedFontSize;
  final double recommendedMarginH;
  final double recommendedMarginV;

  const TemplateDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.atsRating,
    required this.isTwoColumn,
    required this.categories,
    required this.recommendedFont,
    required this.defaultAccent,
    this.recommendedFontSize = 9.5,
    this.recommendedMarginH = 36,
    this.recommendedMarginV = 32,
  });
}

class TemplateCatalog {
  static const List<TemplateDefinition> all = [
    TemplateDefinition(
      id: 'classic',
      name: 'Classic Single',
      description: 'Clean left-aligned ATS standard with crisp hairline rules.',
      atsRating: '99% ATS',
      isTwoColumn: false,
      categories: [TemplateCategory.singleColumn],
      recommendedFont: ResumeFontFamily.sans,
      defaultAccent: 0xFF1F2937,
    ),
    TemplateDefinition(
      id: 'harvard',
      name: 'Harvard Academic',
      description: 'Centered classic serif header with full-width dividers and right dates.',
      atsRating: '100% ATS',
      isTwoColumn: false,
      categories: [TemplateCategory.singleColumn, TemplateCategory.academic],
      recommendedFont: ResumeFontFamily.serif,
      defaultAccent: 0xFF111827,
      recommendedFontSize: 9.8,
      recommendedMarginH: 38,
      recommendedMarginV: 32,
    ),
    TemplateDefinition(
      id: 'modernMinimal',
      name: 'Modern Minimal',
      description: 'Airy contemporary layout with bold accent name and subtle rules.',
      atsRating: '98% ATS',
      isTwoColumn: false,
      categories: [TemplateCategory.singleColumn, TemplateCategory.modern],
      recommendedFont: ResumeFontFamily.sans,
      defaultAccent: 0xFF1E3A8A,
    ),
    TemplateDefinition(
      id: 'techSwe',
      name: 'Tech / SWE',
      description: 'High-signal engineering layout highlighting skills and projects cleanly.',
      atsRating: '99% ATS',
      isTwoColumn: false,
      categories: [TemplateCategory.singleColumn, TemplateCategory.modern],
      recommendedFont: ResumeFontFamily.sans,
      defaultAccent: 0xFF0F766E,
      recommendedFontSize: 9.2,
      recommendedMarginH: 32,
      recommendedMarginV: 28,
    ),
    TemplateDefinition(
      id: 'executive',
      name: 'Executive Band',
      description: 'Authoritative solid header band paired with structured leadership sections.',
      atsRating: '96% ATS',
      isTwoColumn: false,
      categories: [TemplateCategory.singleColumn, TemplateCategory.academic],
      recommendedFont: ResumeFontFamily.serif,
      defaultAccent: 0xFF1E293B,
      recommendedMarginH: 34,
      recommendedMarginV: 26,
    ),
    TemplateDefinition(
      id: 'compact',
      name: 'Compact 1-Page',
      description: 'Tight balanced spacing designed to fit rich careers onto one crisp page.',
      atsRating: '99% ATS',
      isTwoColumn: false,
      categories: [TemplateCategory.singleColumn],
      recommendedFont: ResumeFontFamily.sans,
      defaultAccent: 0xFF334155,
      recommendedFontSize: 8.6,
      recommendedMarginH: 26,
      recommendedMarginV: 22,
    ),
    TemplateDefinition(
      id: 'twoColRight',
      name: 'Two-Col Right Rail',
      description: 'Main experience left (66%), skills/education/certs sidebar right (34%).',
      atsRating: '92% ATS',
      isTwoColumn: true,
      categories: [TemplateCategory.twoColumn, TemplateCategory.modern],
      recommendedFont: ResumeFontFamily.sans,
      defaultAccent: 0xFF2563EB,
      recommendedFontSize: 9.0,
      recommendedMarginH: 28,
      recommendedMarginV: 26,
    ),
    TemplateDefinition(
      id: 'twoColLeft',
      name: 'Two-Col Left Rail',
      description: 'Soft tinted left rail for core details with spacious timeline on right.',
      atsRating: '91% ATS',
      isTwoColumn: true,
      categories: [TemplateCategory.twoColumn, TemplateCategory.modern],
      recommendedFont: ResumeFontFamily.sans,
      defaultAccent: 0xFF0E7490,
      recommendedFontSize: 9.0,
      recommendedMarginH: 26,
      recommendedMarginV: 24,
    ),
    TemplateDefinition(
      id: 'nordic',
      name: 'Nordic Clean',
      description: 'Scandinavian whitespace with tracked uppercase headers and calm hierarchy.',
      atsRating: '98% ATS',
      isTwoColumn: false,
      categories: [TemplateCategory.singleColumn, TemplateCategory.modern],
      recommendedFont: ResumeFontFamily.sans,
      defaultAccent: 0xFF475569,
      recommendedMarginH: 40,
      recommendedMarginV: 34,
    ),
    TemplateDefinition(
      id: 'corporateSplit',
      name: 'Corporate Split',
      description: 'Split header with name left, contact details right, bold accent underline.',
      atsRating: '98% ATS',
      isTwoColumn: false,
      categories: [TemplateCategory.singleColumn, TemplateCategory.academic],
      recommendedFont: ResumeFontFamily.sans,
      defaultAccent: 0xFF1D4ED8,
    ),
    TemplateDefinition(
      id: 'fresher',
      name: 'Entry-Level / Fresher',
      description: 'Elevates education and projects right under summary for graduates.',
      atsRating: '99% ATS',
      isTwoColumn: false,
      categories: [TemplateCategory.singleColumn, TemplateCategory.modern],
      recommendedFont: ResumeFontFamily.sans,
      defaultAccent: 0xFF4F46E5,
    ),
    TemplateDefinition(
      id: 'consultant',
      name: 'Consultant / MBB',
      description: 'Metric-forward structured layout with boxed summary and crisp dividers.',
      atsRating: '99% ATS',
      isTwoColumn: false,
      categories: [TemplateCategory.singleColumn, TemplateCategory.academic],
      recommendedFont: ResumeFontFamily.serif,
      defaultAccent: 0xFF0F172A,
    ),
    TemplateDefinition(
      id: 'editorial',
      name: 'Editorial Accent',
      description: 'Vertical accent bar next to header and headings for subtle distinction.',
      atsRating: '97% ATS',
      isTwoColumn: false,
      categories: [TemplateCategory.singleColumn, TemplateCategory.modern],
      recommendedFont: ResumeFontFamily.serif,
      defaultAccent: 0xFF9F1239,
    ),
    TemplateDefinition(
      id: 'healthcare',
      name: 'Healthcare / Clinical',
      description: 'High-contrast readability with credentials & certifications prioritized.',
      atsRating: '99% ATS',
      isTwoColumn: false,
      categories: [TemplateCategory.singleColumn, TemplateCategory.academic],
      recommendedFont: ResumeFontFamily.sans,
      defaultAccent: 0xFF047857,
    ),
    TemplateDefinition(
      id: 'timeline',
      name: 'Slate Timeline',
      description: 'Date column aligned cleanly beside entries for instant career scanning.',
      atsRating: '94% ATS',
      isTwoColumn: true,
      categories: [TemplateCategory.twoColumn, TemplateCategory.modern],
      recommendedFont: ResumeFontFamily.sans,
      defaultAccent: 0xFF374151,
      recommendedFontSize: 9.2,
      recommendedMarginH: 28,
      recommendedMarginV: 28,
    ),
  ];

  static TemplateDefinition byId(String id) {
    for (final t in all) {
      if (t.id == id) return t;
    }
    return all[2]; // modernMinimal
  }

  static const List<int> accentSwatches = [
    0xFF1E3A8A, // Royal Navy
    0xFF2563EB, // Studio Blue
    0xFF0F766E, // Deep Teal
    0xFF047857, // Emerald
    0xFF4F46E5, // Indigo
    0xFF7C3AED, // Plum
    0xFF9F1239, // Burgundy
    0xFF334155, // Slate
    0xFF111827, // Classic Black
    0xFF92400E, // Amber Bronze
  ];
}
