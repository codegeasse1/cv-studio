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

  static const Set<String> _validShortTokens = {
    'a', 'i', 'c', 'r', 'go', 'js', 'ts', 'py', 'ai', 'ml', 'dl', 'cv', 'ar', 'vr',
    'ui', 'ux', 'qa', 'hr', 'it', 'vp', 'pm', 'ba', 'bs', 'ms', 'ma', 'me', 'be',
    'db', 'os', 'io', 'id', 'ip', 'ci', 'cd', 'pr', 'bi', 'et', 'to', 'in', 'of',
    'on', 'at', 'by', 'as', 'is', 'an', 'or', 'us', 'uk', 'eu', 'ca', 'ny', 'tx',
    'wa', 'sf', 'la', 'up', 'no', 'if', 'my', 'we', 'do', 'co', 're', 'de',
    'vs', 'st', 'dr', 'mr', 'jr', 'sr', 'ii', 'iv',
  };

  static const Set<String> _validNoVowelAcronyms = {
    'aws', 'gcp', 'sql', 'css', 'html', 'xml', 'pdf', 'png', 'jpg', 'svg', 'csv',
    'php', 'npm', 'npx', 'git', 'ssh', 'dns', 'tcp', 'udp', 'tls', 'ssl', 'cdn',
    'jwt', 'k8s', 'tdd', 'bdd', 'ddd', 'sdk', 'api', 'cli', 'gui', 'ide', 'orm',
    'mvc', 'mvvm', 'mvp', 'kpi', 'roi', 'crm', 'erp', 'b2b', 'b2c', 'sre', 'nlp',
    'llm', 'rag', 'rnn', 'cnn', 'mlp', 'ocr', 'hdr', 'fps', 'cpu', 'gpu', 'ram',
    'ssd', 'hdd', 'ios', 'jdk', 'jvm', 'ndk', 'apk', 'aab', 'scss', 'psql', 'grpc',
    'ngrx', 'rxjs', 'lldb', 'sftp', 'http', 'https', 'smtp', 'ldap', 'rbac', 'gdpr',
    'soc2', 'hipaa', 'wcag', 'mbb', 'gpa', 'phd', 'bsc', 'msc', 'mba', 'llb', 'md',
    'rn', 'cpa', 'cfa', 'pmp', 'www', 'ltd', 'inc', 'llc', 'pllc', 'nyc', 'sfo',
    'blv', 'trl', 'hrs', 'yrs', 'min', 'max', 'avg', 'pct', 'qty', 'ref', 'ext',
    'dept', 'mgmt', 'engr', 'dev', 'ops', 'sec', 'sys', 'net', 'pkg', 'src', 'lib',
    'btn', 'cfg', 'env', 'msg', 'tmp', 'url', 'uri', 'uuid', 'utf8', 'json', 'yaml',
    'toml', 'rest', 'soap', 'graphql', 'mysql', 'postgresql', 'sqlite', 'mongodb',
    'c++', 'c#', 'f#', 'ci/cd', 'node.js', 'next.js', 'vue.js', 'nuxt.js',
  };

  static const Set<String> _keyboardMash = {
    'asdf', 'asdfg', 'asdfgh', 'asdfghj', 'qwerty', 'qwert', 'zxcv', 'zxcvb',
    'hjkl', 'lkjh', 'poiu', 'mnbv', 'lorem', 'ipsum', 'dolor', 'amet', 'abcd',
    'abcde', 'abcdef', 'xyz', 'wxyz', 'test', 'testing', 'dummy', 'sample', 'foo',
    'bar', 'baz', 'todo', 'tbd', 'blah', 'stuff', 'random', 'gibberish', 'hahaha',
    'hehehe', 'lalala',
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

  /// Returns true if a standalone token looks like gibberish, keyboard mash,
  /// repeated-character spam, or symbol noise (e.g. "hh", "yyy", "wuwuwu",
  /// "suhshs", "ajsj", "-#-#-", "ahsh").
  static bool _isGibberishToken(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'^[,.;:()\[\]{}"\x27!?]+|[,.;:()\[\]{}"\x27!?]+$'), '');
    if (cleaned.isEmpty) return false;
    final lower = cleaned.toLowerCase();

    // Ignore pure numbers, currency, percentages, URLs, emails
    if (RegExp(r'^[\$€£]?\d+([.,]\d+)*[%+kKmMbBxX]?$').hasMatch(cleaned)) return false;
    if (cleaned.contains('@') || lower.contains('http') || lower.contains('.com') || lower.contains('.dev') || lower.contains('.io') || lower.contains('.org')) {
      return false;
    }
    if (_validNoVowelAcronyms.contains(lower)) return false;
    if (_keyboardMash.contains(lower)) return true;

    // Symbol spam like "-#-#-", "***", "@#$"
    final alphaNumCount = RegExp(r'[a-zA-Z0-9]').allMatches(cleaned).length;
    if (cleaned.length >= 2 && alphaNumCount == 0) {
      // Allow normal separators like '-', '/', '&', '–', '—', '•'
      if (RegExp(r'^[-–—/&•|+:]+$').hasMatch(cleaned) && cleaned.length <= 2) return false;
      return true;
    }
    if (cleaned.length >= 3 && (alphaNumCount / cleaned.length) < 0.5) {
      return true;
    }

    // Pure alphabetic analysis
    final lettersOnly = lower.replaceAll(RegExp(r'[^a-z]'), '');
    if (lettersOnly.isEmpty) return false;

    // 1-2 letter words not in valid abbreviations
    if (lettersOnly.length == 2 && !_validShortTokens.contains(lettersOnly)) {
      if (lettersOnly[0] == lettersOnly[1]) return true; // "hh", "yy", "aa"
    }

    // All identical letters of length >= 2 (e.g. "hhh", "yyy", "xxxx")
    if (lettersOnly.length >= 2 && lettersOnly.split('').toSet().length == 1) {
      return true;
    }

    // 3+ repeated consecutive characters (e.g. "hellooo", "aaab")
    if (RegExp(r'([a-z])\1\1').hasMatch(lettersOnly)) {
      return true;
    }

    // Repeated 2-char or 3-char syllable loops (e.g. "wuwuwu", "ahah", "ababab")
    if (RegExp(r'^([a-z]{2,3})\1+$').hasMatch(lettersOnly)) {
      return true;
    }
    if (lettersOnly.length >= 6 && RegExp(r'([a-z]{2})\1\1').hasMatch(lettersOnly)) {
      return true;
    }

    // Missing vowels in word >= 4 letters (e.g. "ajsj", "suhshs" has 'u' so caught below)
    final vowelCount = RegExp(r'[aeiouy]').allMatches(lettersOnly).length;
    if (lettersOnly.length >= 4 && vowelCount == 0) {
      return true;
    }

    // 4+ consecutive consonants in non-acronym words >= 4 letters (e.g. "suhshs", "shsh", "bcdf")
    if (RegExp(r'[bcdfghjklmnpqrstvwxz]{4,}').hasMatch(lettersOnly)) {
      return true;
    }

    // Alternating/weird mash patterns like "ajsj", "ahsh", "wiuw", "kans" -> low unique chars or rare bigrams
    if (lettersOnly.length >= 4) {
      final uniqueChars = lettersOnly.split('').toSet().length;
      if (uniqueChars <= 2 && lettersOnly.length >= 4) {
        return true; // e.g. "abab", "ahah", "wuwu"
      }
      // Impossible endings / rare consonant clusters in resume prose
      if (RegExp(r'(sj|js|shs|hsh|qw|zq|qz|jx|xj|vx|xv|zx|xz|jf|fj|dk|kd|kg|gk|wv|vw|iuw|uwu|hshs)').hasMatch(lettersOnly)) {
        return true;
      }
      // Unusually low vowel ratio in longer words (>= 6 letters)
      if (lettersOnly.length >= 6 && (vowelCount / lettersOnly.length) < 0.2) {
        return true;
      }
    }

    return false;
  }

  /// Validates a date field string (e.g. "2022-04", "2023", "Jan 2024", "Present").
  static String? _validateDateString(String raw, String fieldLabel) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final lower = trimmed.toLowerCase();
    if (lower == 'present' || lower == 'current') return null;

    final maxYear = DateTime.now().year + 6;
    final yearMatches = RegExp(r'\b(\d{4})\b').allMatches(trimmed).toList();
    if (yearMatches.isEmpty) {
      // Check if it looks like a month name without year or pure gibberish
      if (RegExp(r'^(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*$', caseSensitive: false).hasMatch(trimmed)) {
        return null;
      }
      return '$fieldLabel: "$trimmed" is not a valid date';
    }
    for (final m in yearMatches) {
      final year = int.tryParse(m.group(1)!);
      if (year != null && (year < 1960 || year > maxYear)) {
        return '$fieldLabel: invalid year "$year"';
      }
    }
    return null;
  }

  static AtsReport analyze(ResumeDocument doc) {
    final issues = <AtsIssue>[];
    final plainText = PlainTextExporter.exportResume(doc);
    final words = plainText.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final wordCount = words.length;

    // 1. Collect all visible field texts for real gibberish / placeholder / date auditing
    final junkTokens = <String>{};
    final dateErrors = <String>[];
    final placeholderWarnings = <String>[];
    int totalCheckedTokens = 0;

    void inspectText(String text, {bool isTitle = false}) {
      final t = text.trim();
      if (t.isEmpty) return;
      final tokens = t.split(RegExp(r'\s+'));
      for (final tok in tokens) {
        totalCheckedTokens++;
        if (_isGibberishToken(tok)) {
          junkTokens.add(tok.trim());
        }
      }
      // Flag single-word ultra-short title like "hh"
      if (isTitle) {
        final alpha = t.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
        if (alpha.length <= 2 && alpha.isNotEmpty && !_validShortTokens.contains(alpha)) {
          junkTokens.add(t);
        }
      }
    }

    void checkDate(String raw, String label) {
      final err = _validateDateString(raw, label);
      if (err != null) dateErrors.add(err);
    }

    // Contact checks
    final fullName = doc.contact.visibleFullName.trim();
    final email = doc.contact.isVisible('email') ? doc.contact.email.trim() : '';
    final phone = doc.contact.isVisible('phone') ? doc.contact.phone.trim() : '';
    final location = doc.contact.isVisible('location') ? doc.contact.location.trim() : '';
    inspectText(fullName, isTitle: true);
    inspectText(doc.contact.visibleHeadline, isTitle: true);
    if (email.toLowerCase().contains('example.com')) {
      placeholderWarnings.add('Replace sample email "$email" with your real email.');
    }
    if (phone.contains('555-0194')) {
      placeholderWarnings.add('Replace sample phone "$phone" with your real number.');
    }

    // Visible sections content quality scan
    final visibleTypes = doc.sectionOrder.where((s) => s.visible).map((s) => s.type).toSet();
    final visibleCustomIds = doc.sectionOrder.where((s) => s.visible && s.type == SectionType.custom).map((s) => s.id).toSet();

    if (visibleTypes.contains(SectionType.summary)) {
      inspectText(doc.summary);
    }
    if (visibleTypes.contains(SectionType.experience)) {
      for (final e in doc.experience) {
        if (e.isVisible('role')) inspectText(e.role, isTitle: true);
        if (e.isVisible('company')) inspectText(e.company, isTitle: true);
        if (e.isVisible('location')) inspectText(e.location);
        if (e.isVisible('date')) {
          checkDate(e.startDate, 'Experience start');
          if (!e.isCurrent) checkDate(e.endDate, 'Experience end');
        }
        if (e.isVisible('bullets')) {
          for (final b in e.bullets) {
            inspectText(b);
          }
        }
      }
    }
    if (visibleTypes.contains(SectionType.education)) {
      for (final ed in doc.education) {
        if (ed.isVisible('institution')) inspectText(ed.institution, isTitle: true);
        if (ed.isVisible('degree')) inspectText('${ed.degree} ${ed.field}');
        if (ed.isVisible('location')) inspectText(ed.location);
        if (ed.isVisible('date')) {
          checkDate(ed.startDate, 'Education start');
          checkDate(ed.endDate, 'Education end');
        }
        if (ed.isVisible('highlights')) {
          for (final h in ed.highlights) {
            inspectText(h);
          }
        }
      }
    }
    if (visibleTypes.contains(SectionType.skills)) {
      for (final g in doc.skills) {
        if (g.isVisible('category')) inspectText(g.category);
        if (g.isVisible('items')) {
          for (final s in g.items) {
            inspectText(s);
          }
        }
      }
    }
    if (visibleTypes.contains(SectionType.projects)) {
      for (final p in doc.projects) {
        if (p.isVisible('name')) inspectText(p.name, isTitle: true);
        if (p.isVisible('role')) inspectText(p.role);
        if (p.isVisible('technologies')) inspectText(p.technologies);
        if (p.isVisible('date')) {
          checkDate(p.startDate, 'Project start');
          checkDate(p.endDate, 'Project end');
        }
        if (p.isVisible('bullets')) {
          for (final b in p.bullets) {
            inspectText(b);
          }
        }
      }
    }
    if (visibleTypes.contains(SectionType.certifications)) {
      for (final c in doc.certifications) {
        if (c.isVisible('name')) inspectText(c.name, isTitle: true);
        if (c.isVisible('issuer')) inspectText(c.issuer);
        if (c.isVisible('date')) checkDate(c.date, 'Certification date');
      }
    }
    if (visibleTypes.contains(SectionType.awards)) {
      for (final a in doc.awards) {
        if (a.isVisible('title')) inspectText(a.title, isTitle: true);
        if (a.isVisible('issuer')) inspectText(a.issuer, isTitle: true);
        if (a.isVisible('date')) checkDate(a.date, 'Award date');
        if (a.isVisible('description')) inspectText(a.description);
      }
    }
    if (visibleTypes.contains(SectionType.languages)) {
      for (final l in doc.languages) {
        inspectText(l.name, isTitle: true);
        if (l.isVisible('proficiency')) inspectText(l.proficiency);
      }
    }
    if (visibleTypes.contains(SectionType.publications)) {
      for (final pub in doc.publications) {
        if (pub.isVisible('title')) inspectText(pub.title, isTitle: true);
        if (pub.isVisible('publisher')) inspectText(pub.publisher, isTitle: true);
        if (pub.isVisible('date')) checkDate(pub.date, 'Publication date');
        if (pub.isVisible('link')) inspectText(pub.link);
        if (pub.isVisible('summary')) inspectText(pub.summary);
      }
    }
    if (visibleTypes.contains(SectionType.volunteer)) {
      for (final v in doc.volunteer) {
        if (v.isVisible('role')) inspectText(v.role, isTitle: true);
        if (v.isVisible('organization')) inspectText(v.organization, isTitle: true);
        if (v.isVisible('date')) {
          checkDate(v.startDate, 'Volunteer start');
          checkDate(v.endDate, 'Volunteer end');
        }
        if (v.isVisible('bullets')) {
          for (final b in v.bullets) {
            inspectText(b);
          }
        }
      }
    }
    for (final cs in doc.customSections) {
      if (!visibleCustomIds.contains(cs.id)) continue;
      inspectText(cs.title, isTitle: true);
      for (final it in cs.items) {
        if (it.isVisible('heading')) inspectText(it.heading, isTitle: true);
        if (it.isVisible('subheading')) inspectText(it.subheading, isTitle: true);
        if (it.isVisible('date')) checkDate(it.date, '${cs.title} date');
        if (it.isVisible('bullets')) {
          for (final b in it.bullets) {
            inspectText(b);
          }
        }
      }
    }

    // 1. Contact Info (15 pts)
    int contactScore = 0;
    if (fullName.isNotEmpty) {
      contactScore += 4;
    } else {
      issues.add(const AtsIssue(
        title: 'Missing full name',
        detail: 'Add your full name at the top of the resume header.',
        severity: AtsSeverity.error,
        category: 'Contact',
      ));
    }
    if (RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      contactScore += email.toLowerCase().contains('example.com') ? 2 : 4;
    } else {
      issues.add(const AtsIssue(
        title: 'Missing or invalid email',
        detail: 'Include a professional email address so recruiters can reach you.',
        severity: AtsSeverity.error,
        category: 'Contact',
      ));
    }
    if (phone.isNotEmpty) {
      contactScore += phone.contains('555-0194') ? 1 : 3;
    } else {
      issues.add(const AtsIssue(
        title: 'Missing phone number',
        detail: 'Adding a phone number increases callback readiness.',
        severity: AtsSeverity.warning,
        category: 'Contact',
      ));
    }
    if (location.isNotEmpty) {
      contactScore += 2;
    } else {
      issues.add(const AtsIssue(
        title: 'Missing location',
        detail: 'Add at least City, State/Country.',
        severity: AtsSeverity.warning,
        category: 'Contact',
      ));
    }
    final hasLinks = doc.contact.contactLineItems.any(
      (s) => s.toLowerCase().contains('linkedin') || s.toLowerCase().contains('github') || s.contains('.'),
    );
    if (hasLinks && doc.contact.contactLineItems.length >= 4) {
      contactScore += 2;
    } else {
      issues.add(const AtsIssue(
        title: 'Add a professional link',
        detail: 'Include LinkedIn, GitHub, or portfolio link to boost credibility.',
        severity: AtsSeverity.warning,
        category: 'Contact',
      ));
    }
    for (final w in placeholderWarnings) {
      issues.add(AtsIssue(
        title: 'Placeholder contact info',
        detail: w,
        severity: AtsSeverity.warning,
        category: 'Contact',
      ));
    }

    // 2. Content Quality & Authenticity (25 pts) — REAL gibberish & date validation!
    int qualityScore = 25;
    if (junkTokens.isNotEmpty) {
      final sample = junkTokens.take(10).join(', ');
      final extra = junkTokens.length > 10 ? ' (+${junkTokens.length - 10} more)' : '';
      qualityScore -= (junkTokens.length * 4).clamp(5, 25);
      issues.add(AtsIssue(
        title: 'Gibberish / unreadable text detected (${junkTokens.length})',
        detail: 'Remove or rewrite nonsense entries: $sample$extra',
        severity: AtsSeverity.error,
        category: 'Quality',
      ));
    }
    if (dateErrors.isNotEmpty) {
      qualityScore -= (dateErrors.length * 5).clamp(5, 18);
      issues.add(AtsIssue(
        title: 'Invalid or unreadable dates (${dateErrors.length})',
        detail: dateErrors.take(4).join(' • '),
        severity: AtsSeverity.error,
        category: 'Quality',
      ));
    }
    if (junkTokens.isEmpty && dateErrors.isEmpty && wordCount >= 50) {
      issues.add(const AtsIssue(
        title: 'Clean, authentic text',
        detail: 'No gibberish tokens, symbol spam, or invalid dates detected.',
        severity: AtsSeverity.pass,
        category: 'Quality',
      ));
    }
    qualityScore = qualityScore.clamp(0, 25);

    // 3. Section Completeness (20 pts)
    int sectionsScore = 0;
    if (doc.summary.trim().length >= 60) {
      sectionsScore += 4;
    } else {
      issues.add(const AtsIssue(
        title: 'Weak or missing summary',
        detail: 'Write a 2–3 line summary (60–350 characters) highlighting your target role and top impact.',
        severity: AtsSeverity.warning,
        category: 'Sections',
      ));
    }
    if (doc.experience.isNotEmpty) {
      sectionsScore += 7;
    } else {
      issues.add(const AtsIssue(
        title: 'No work experience added',
        detail: 'Add internships, jobs, or freelance roles to strengthen ATS relevance.',
        severity: AtsSeverity.error,
        category: 'Sections',
      ));
    }
    if (doc.education.isNotEmpty) {
      sectionsScore += 4;
    } else {
      issues.add(const AtsIssue(
        title: 'Missing education section',
        detail: 'List your degree, university, or relevant training.',
        severity: AtsSeverity.warning,
        category: 'Sections',
      ));
    }
    final totalSkills = doc.skills.fold<int>(
      0,
      (sum, g) => sum + (g.isVisible('items') ? g.items.where((s) => s.trim().isNotEmpty).length : 0),
    );
    if (totalSkills >= 6) {
      sectionsScore += 5;
    } else {
      issues.add(AtsIssue(
        title: 'Too few skills listed ($totalSkills)',
        detail: 'Aim for 8–20 relevant hard skills, tools, and technologies grouped clearly.',
        severity: totalSkills == 0 ? AtsSeverity.error : AtsSeverity.warning,
        category: 'Sections',
      ));
    }

    // 4. Impact & Bullet Quality (25 pts)
    final allBullets = <String>[
      for (final e in doc.experience)
        if (e.isVisible('bullets')) ...e.bullets.where((b) => b.trim().isNotEmpty),
      for (final p in doc.projects)
        if (p.isVisible('bullets')) ...p.bullets.where((b) => b.trim().isNotEmpty),
      for (final v in doc.volunteer)
        if (v.isVisible('bullets')) ...v.bullets.where((b) => b.trim().isNotEmpty),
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
      impactScore += (metricRatio * 12).round().clamp(0, 12);
      impactScore += (verbRatio * 9).round().clamp(0, 9);
      impactScore += weakCount == 0 ? 2 : (2 - weakCount).clamp(0, 2);
      impactScore += tooLongCount == 0 ? 2 : (2 - tooLongCount).clamp(0, 2);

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
          detail: 'Replace starters like "Responsible for" or "Helped" with action verbs.',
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

    // 5. Formatting & Length (15 pts)
    int formatScore = 0;
    final tpl = TemplateCatalog.byId(doc.style.templateId);
    if (!tpl.isTwoColumn) {
      formatScore += 6;
      issues.add(AtsIssue(
        title: 'Single-column ATS-safe template',
        detail: '${tpl.name} uses linear reading order preferred by legacy ATS parsers.',
        severity: AtsSeverity.pass,
        category: 'Formatting',
      ));
    } else {
      formatScore += 4;
      issues.add(AtsIssue(
        title: 'Two-column template active',
        detail: '${tpl.name} keeps clean text order, though single-column scores highest on older ATS.',
        severity: AtsSeverity.warning,
        category: 'Formatting',
      ));
    }

    if (wordCount >= 220 && wordCount <= 950) {
      formatScore += 6;
    } else if (wordCount < 220) {
      formatScore += 2;
      issues.add(AtsIssue(
        title: 'Resume looks thin ($wordCount words)',
        detail: 'Aim for 300–750 words to give ATS parsers enough context and keywords.',
        severity: AtsSeverity.warning,
        category: 'Formatting',
      ));
    } else {
      formatScore += 3;
      issues.add(AtsIssue(
        title: 'Resume may be dense ($wordCount words)',
        detail: 'Trim older or repetitive bullets to stay sharp and readable.',
        severity: AtsSeverity.warning,
        category: 'Formatting',
      ));
    }

    if (doc.style.baseFontSize >= 8.5 && doc.style.baseFontSize <= 11.5) {
      formatScore += 3;
    } else {
      issues.add(const AtsIssue(
        title: 'Unusual body font size',
        detail: 'Recommended ATS body size is between 9.0 pt and 11.0 pt.',
        severity: AtsSeverity.warning,
        category: 'Formatting',
      ));
    }

    final categories = [
      AtsCategoryScore(name: 'Contact', score: contactScore, maxScore: 15),
      AtsCategoryScore(name: 'Quality', score: qualityScore, maxScore: 25),
      AtsCategoryScore(name: 'Sections', score: sectionsScore, maxScore: 20),
      AtsCategoryScore(name: 'Impact', score: impactScore, maxScore: 25),
      AtsCategoryScore(name: 'Formatting', score: formatScore, maxScore: 15),
    ];

    int overall = categories.fold<int>(0, (s, c) => s + c.score).clamp(0, 100);

    // Apply realistic hard caps when gibberish or invalid dates are present
    final totalBadItems = junkTokens.length + dateErrors.length;
    final junkRatio = totalCheckedTokens == 0 ? 0.0 : junkTokens.length / totalCheckedTokens;
    if (junkRatio > 0.25) {
      overall = overall.clamp(0, 22);
    } else if (totalBadItems >= 6) {
      overall = overall.clamp(0, 42);
    } else if (totalBadItems >= 3) {
      overall = overall.clamp(0, 62);
    } else if (totalBadItems >= 1) {
      overall = overall.clamp(0, 78);
    }

    // Place errors first so users immediately spot what dropped their score
    issues.sort((a, b) => b.severity.index.compareTo(a.severity.index));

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

    final tokenRegex = RegExp(r'[a-z][a-z0-9+#./-]{2,}');
    final freq = <String, int>{};

    for (final m in tokenRegex.allMatches(jdLower)) {
      var token = m.group(0)!.replaceAll(RegExp(r'^[./-]+|[./-]+$'), '');
      if (token.length < 3 || _stopWords.contains(token)) continue;
      if (RegExp(r'^\d+$').hasMatch(token)) continue;
      freq[token] = (freq[token] ?? 0) + 1;
    }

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
