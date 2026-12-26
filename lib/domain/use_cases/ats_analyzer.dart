import '../models/ats_models.dart';
import '../models/resume_models.dart';
import '../models/template_definition.dart';
import 'plain_text_exporter.dart';

class AtsAnalyzer {
  static const Set<String> _strongVerbs = {
    'accelerated', 'achieved', 'architected', 'automated', 'built', 'championed',
    'created', 'decreased', 'delivered', 'designed', 'developed', 'directed',
    'drove', 'eliminated', 'engineered', 'established', 'executed', 'expanded',
    'generated', 'grew', 'implemented', 'improved', 'increased', 'initiated',
    'launched', 'led', 'maintained', 'mentored', 'migrated', 'modernized',
    'negotiated', 'optimized', 'orchestrated', 'owned', 'pioneered', 'produced',
    'rebuilt', 'reduced', 'redesigned', 'refactored', 'resolved', 'revamped',
    'scaled', 'shipped', 'simplified', 'spearheaded', 'standardized', 'streamlined',
    'strengthened', 'transformed', 'upgraded',
  };

  static const Set<String> _weakOpeners = {
    'responsible for', 'helped', 'assisted', 'worked on', 'duties included',
    'was tasked', 'participated in', 'handled', 'involved in',
  };

  static const Set<String> _stopWords = {
    'the', 'and', 'for', 'with', 'that', 'this', 'from', 'have', 'will', 'your',
    'are', 'our', 'about', 'you', 'they', 'them', 'their', 'been', 'were', 'was',
    'into', 'over', 'such', 'also', 'more', 'most', 'some', 'than', 'then', 'when',
    'what', 'where', 'which', 'who', 'while', 'within', 'without', 'able', 'other',
    'both', 'all', 'any', 'each', 'can', 'may', 'must', 'should', 'would', 'could',
    'well', 'very', 'just', 'like', 'work', 'working', 'role', 'team', 'years',
    'year', 'experience', 'including', 'preferred', 'required', 'plus', 'strong',
    'skills', 'ability', 'good', 'great', 'new', 'using', 'used', 'make', 'across',
    'based', 'related', 'support', 'join', 'company', 'position', 'job', 'apply',
    'benefits', 'equal', 'opportunity', 'employer', 'salary', 'bonus', 'remote',
    'hybrid', 'office', 'full', 'time', 'part', 'candidate', 'ideal', 'help',
    'looking', 'seeking', 'degree', 'bachelor', 'master', 'minimum', 'knowledge',
    'understanding', 'familiarity', 'build', 'building', 'ensure', 'environment',
    'through', 'between', 'after', 'before', 'during', 'high', 'quality', 'best',
  };

  static AtsReport analyze(ResumeDocument doc) {
    final issues = <AtsIssue>[];
    final plainText = PlainTextExporter.exportResume(doc);
    final words = plainText.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final wordCount = words.length;

    // 1. Contact Info (20 pts)
    int contactScore = 0;
    if (doc.contact.fullName.trim().isNotEmpty) {
      contactScore += 5;
    } else {
      issues.add(const AtsIssue(
        title: 'Missing full name',
        detail: 'Add your full name at the top of the resume header.',
        severity: AtsSeverity.error,
        category: 'Contact',
      ));
    }
    if (RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(doc.contact.email.trim())) {
      contactScore += 5;
    } else {
      issues.add(const AtsIssue(
        title: 'Missing or invalid email',
        detail: 'Include a professional email address so recruiters can reach you.',
        severity: AtsSeverity.error,
        category: 'Contact',
      ));
    }
    if (doc.contact.phone.trim().isNotEmpty) {
      contactScore += 4;
    } else {
      issues.add(const AtsIssue(
        title: 'Missing phone number',
        detail: 'Adding a phone number increases callback readiness.',
        severity: AtsSeverity.warning,
        category: 'Contact',
      ));
    }
    if (doc.contact.location.trim().isNotEmpty) {
      contactScore += 3;
    } else {
      issues.add(const AtsIssue(
        title: 'Missing location',
        detail: 'Add at least City, State/Country (no full street address needed).',
        severity: AtsSeverity.warning,
        category: 'Contact',
      ));
    }
    if (doc.contact.linkedin.trim().isNotEmpty || doc.contact.github.trim().isNotEmpty || doc.contact.website.trim().isNotEmpty) {
      contactScore += 3;
    } else {
      issues.add(const AtsIssue(
        title: 'No professional link',
        detail: 'Include a LinkedIn, GitHub, or portfolio link to boost credibility.',
        severity: AtsSeverity.warning,
        category: 'Contact',
      ));
    }

    // 2. Section Completeness (25 pts)
    int sectionsScore = 0;
    if (doc.summary.trim().length >= 60) {
      sectionsScore += 6;
    } else {
      issues.add(const AtsIssue(
        title: 'Weak or missing summary',
        detail: 'Write a 2–3 line summary (60–350 characters) highlighting your target role and top impact.',
        severity: doc.summary.trim().isEmpty ? AtsSeverity.warning : AtsSeverity.warning,
        category: 'Sections',
      ));
    }
    if (doc.experience.isNotEmpty) {
      sectionsScore += 8;
    } else {
      issues.add(const AtsIssue(
        title: 'No work experience added',
        detail: 'Add internships, jobs, or freelance roles to strengthen ATS relevance.',
        severity: AtsSeverity.error,
        category: 'Sections',
      ));
    }
    if (doc.education.isNotEmpty) {
      sectionsScore += 5;
    } else {
      issues.add(const AtsIssue(
        title: 'Missing education section',
        detail: 'List your degree, university, or relevant training.',
        severity: AtsSeverity.warning,
        category: 'Sections',
      ));
    }
    final totalSkills = doc.skills.fold<int>(0, (sum, g) => sum + g.items.where((s) => s.trim().isNotEmpty).length);
    if (totalSkills >= 6) {
      sectionsScore += 6;
    } else {
      issues.add(AtsIssue(
        title: 'Too few skills listed ($totalSkills)',
        detail: 'Aim for 8–20 relevant hard skills, tools, and technologies grouped clearly.',
        severity: totalSkills == 0 ? AtsSeverity.error : AtsSeverity.warning,
        category: 'Sections',
      ));
    }

    // 3. Impact & Bullet Quality (30 pts)
    final allBullets = <String>[
      for (final e in doc.experience) ...e.bullets.where((b) => b.trim().isNotEmpty),
      for (final p in doc.projects) ...p.bullets.where((b) => b.trim().isNotEmpty),
      for (final v in doc.volunteer) ...v.bullets.where((b) => b.trim().isNotEmpty),
    ];
    final metricRegex = RegExp(r'(\d+%|\$[\d,]+|\b\d+[kKmMbB+]?\b|\b\d+x\b)');
    int quantifiedCount = 0;
    int strongStartCount = 0;
    int weakCount = 0;
    int tooLongCount = 0;

    for (final raw in allBullets) {
      final b = raw.trim();
      final lower = b.toLowerCase();
      if (metricRegex.hasMatch(b)) quantifiedCount++;
      final firstWord = lower.split(RegExp(r'\s+')).first.replaceAll(RegExp(r'[^a-z]'), '');
      if (_strongVerbs.contains(firstWord)) strongStartCount++;
      if (_weakOpeners.any((w) => lower.startsWith(w))) weakCount++;
      if (b.split(RegExp(r'\s+')).length > 35) tooLongCount++;
    }

    int impactScore = 0;
    if (allBullets.isNotEmpty) {
      final metricRatio = quantifiedCount / allBullets.length;
      final verbRatio = strongStartCount / allBullets.length;
      impactScore += (metricRatio * 14).round().clamp(0, 14);
      impactScore += (verbRatio * 10).round().clamp(0, 10);
      impactScore += weakCount == 0 ? 3 : (3 - weakCount).clamp(0, 3);
      impactScore += tooLongCount == 0 ? 3 : (3 - tooLongCount).clamp(0, 3);

      if (metricRatio >= 0.4) {
        issues.add(AtsIssue(
          title: 'Strong quantified impact',
          detail: '$quantifiedCount of ${allBullets.length} bullets contain numbers or metrics.',
          severity: AtsSeverity.pass,
          category: 'Impact',
        ));
      } else {
        issues.add(AtsIssue(
          title: 'Add more measurable metrics',
          detail: 'Only $quantifiedCount/${allBullets.length} bullets include numbers (%, \$, time saved, scale).',
          severity: AtsSeverity.warning,
          category: 'Impact',
        ));
      }
      if (weakCount > 0) {
        issues.add(AtsIssue(
          title: 'Weak phrase starters detected ($weakCount)',
          detail: 'Replace starters like "Responsible for" or "Helped" with action verbs (Built, Led, Reduced).',
          severity: AtsSeverity.warning,
          category: 'Impact',
        ));
      }
      if (tooLongCount > 0) {
        issues.add(AtsIssue(
          title: 'Long bullet points ($tooLongCount)',
          detail: 'Keep bullets concise (12–28 words) so recruiters and parsers scan quickly.',
          severity: AtsSeverity.warning,
          category: 'Impact',
        ));
      }
    } else {
      issues.add(const AtsIssue(
        title: 'No bullet points found',
        detail: 'Add achievement bullets under Work Experience or Projects.',
        severity: AtsSeverity.error,
        category: 'Impact',
      ));
    }

    // 4. Formatting & Length (25 pts)
    int formatScore = 0;
    final tpl = TemplateCatalog.byId(doc.style.templateId);
    if (!tpl.isTwoColumn) {
      formatScore += 10;
      issues.add(AtsIssue(
        title: 'Single-column ATS-safe template',
        detail: '${tpl.name} uses linear reading order preferred by legacy ATS parsers.',
        severity: AtsSeverity.pass,
        category: 'Formatting',
      ));
    } else {
      formatScore += 7;
      issues.add(AtsIssue(
        title: 'Two-column template active',
        detail: '${tpl.name} looks modern and keeps clean text order, but single-column scores highest on older ATS.',
        severity: AtsSeverity.warning,
        category: 'Formatting',
      ));
    }

    if (wordCount >= 220 && wordCount <= 950) {
      formatScore += 10;
      issues.add(AtsIssue(
        title: 'Ideal resume length ($wordCount words)',
        detail: 'Fits cleanly in the sweet spot for 1–2 page recruiter screening.',
        severity: AtsSeverity.pass,
        category: 'Formatting',
      ));
    } else if (wordCount < 220) {
      formatScore += 4;
      issues.add(AtsIssue(
        title: 'Resume looks thin ($wordCount words)',
        detail: 'Aim for 300–750 words to give ATS parsers enough context and keywords.',
        severity: AtsSeverity.warning,
        category: 'Formatting',
      ));
    } else {
      formatScore += 6;
      issues.add(AtsIssue(
        title: 'Resume may be dense ($wordCount words)',
        detail: 'Trim older or repetitive bullets to stay sharp and readable.',
        severity: AtsSeverity.warning,
        category: 'Formatting',
      ));
    }

    if (doc.style.baseFontSize >= 8.5 && doc.style.baseFontSize <= 11.5) {
      formatScore += 5;
    } else {
      issues.add(const AtsIssue(
        title: 'Unusual body font size',
        detail: 'Recommended ATS body size is between 9.0 pt and 11.0 pt.',
        severity: AtsSeverity.warning,
        category: 'Formatting',
      ));
    }

    final categories = [
      AtsCategoryScore(name: 'Contact', score: contactScore, maxScore: 20),
      AtsCategoryScore(name: 'Sections', score: sectionsScore, maxScore: 25),
      AtsCategoryScore(name: 'Impact', score: impactScore, maxScore: 30),
      AtsCategoryScore(name: 'Formatting', score: formatScore, maxScore: 25),
    ];

    final overall = categories.fold<int>(0, (s, c) => s + c.score).clamp(0, 100);
    return AtsReport(
      overallScore: overall,
      categories: categories,
      issues: issues,
      wordCount: wordCount,
      bulletCount: allBullets.length,
      quantifiedBulletCount: quantifiedCount,
    );
  }

  static JdMatchResult matchJobDescription(ResumeDocument doc, String jobDescription) {
    final jdLower = jobDescription.toLowerCase();
    final resumeLower = PlainTextExporter.exportResume(doc).toLowerCase();

    if (jdLower.trim().isEmpty) {
      return const JdMatchResult(
        matchPercent: 0,
        matchedKeywords: [],
        missingKeywords: [],
        totalExtracted: 0,
      );
    }

    // Extract single tokens and important tech terms like c++, c#, node.js, ci/cd
    final tokenRegex = RegExp(r'[a-z][a-z0-9+#./-]{2,}');
    final freq = <String, int>{};

    for (final m in tokenRegex.allMatches(jdLower)) {
      var token = m.group(0)!.replaceAll(RegExp(r'^[./-]+|[./-]+$'), '');
      if (token.length < 3 || _stopWords.contains(token)) continue;
      if (RegExp(r'^\d+$').hasMatch(token)) continue;
      freq[token] = (freq[token] ?? 0) + 1;
    }

    // Prioritize higher-frequency keywords and take top 28
    final ranked = freq.entries.toList()
      ..sort((a, b) {
        final cmp = b.value.compareTo(a.value);
        return cmp != 0 ? cmp : b.key.length.compareTo(a.key.length);
      });

    final topKeywords = ranked.take(28).map((e) => e.key).toList();
    final matched = <String>[];
    final missing = <String>[];

    for (final kw in topKeywords) {
      final escaped = RegExp.escape(kw);
      final found = RegExp('(^|[^a-z0-9+#])$escaped([^a-z0-9+#]|\$)').hasMatch(resumeLower);
      if (found) {
        matched.add(kw);
      } else {
        missing.add(kw);
      }
    }

    final percent = topKeywords.isEmpty ? 0 : ((matched.length / topKeywords.length) * 100).round();
    return JdMatchResult(
      matchPercent: percent,
      matchedKeywords: matched,
      missingKeywords: missing,
      totalExtracted: topKeywords.length,
    );
  }
}
