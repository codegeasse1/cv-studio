enum AtsSeverity { pass, warning, error }

class AtsIssue {
  final String title;
  final String detail;
  final AtsSeverity severity;
  final String category;

  const AtsIssue({
    required this.title,
    required this.detail,
    required this.severity,
    required this.category,
  });
}

class AtsCategoryScore {
  final String name;
  final int score;
  final int maxScore;

  const AtsCategoryScore({
    required this.name,
    required this.score,
    required this.maxScore,
  });

  double get ratio => maxScore == 0 ? 0 : score / maxScore;
}

class AtsReport {
  final int overallScore;
  final List<AtsCategoryScore> categories;
  final List<AtsIssue> issues;
  final int wordCount;
  final int bulletCount;
  final int quantifiedBulletCount;

  const AtsReport({
    required this.overallScore,
    required this.categories,
    required this.issues,
    required this.wordCount,
    required this.bulletCount,
    required this.quantifiedBulletCount,
  });

  String get gradeLabel {
    if (overallScore >= 88) return 'Excellent';
    if (overallScore >= 72) return 'Strong';
    if (overallScore >= 55) return 'Needs Polish';
    return 'Critical Gaps';
  }
}

class JdMatchResult {
  final int matchPercent;
  final List<String> matchedKeywords;
  final List<String> missingKeywords;
  final int totalExtracted;

  const JdMatchResult({
    required this.matchPercent,
    required this.matchedKeywords,
    required this.missingKeywords,
    required this.totalExtracted,
  });
}
