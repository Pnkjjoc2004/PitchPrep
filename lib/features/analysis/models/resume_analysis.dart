/// Model for impact suggestions with detailed examples
class ImpactSuggestion {
  final String title;
  final String description;
  final String example;

  const ImpactSuggestion({
    required this.title,
    required this.description,
    required this.example,
  });

  factory ImpactSuggestion.fromJson(Map<String, dynamic> json) {
    return ImpactSuggestion(
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      example: json['example'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'title': title, 'description': description, 'example': example};
  }
}

/// Model for complete resume analysis results
class ResumeAnalysis {
  final String mainRole;
  final int atsScore;
  final List<String> strengths;
  final List<String> missingSkills;
  final List<ImpactSuggestion> impactSuggestions;
  final List<String> optimizationTips;

  const ResumeAnalysis({
    required this.mainRole,
    required this.atsScore,
    required this.strengths,
    required this.missingSkills,
    required this.impactSuggestions,
    required this.optimizationTips,
  });

  factory ResumeAnalysis.fromJson(Map<String, dynamic> json) {
    return ResumeAnalysis(
      mainRole: json['mainRole'] as String? ?? 'Professional',
      atsScore: json['atsScore'] as int? ?? 0,
      strengths:
          (json['strengths'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      missingSkills:
          (json['missingSkills'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      impactSuggestions:
          (json['impactSuggestions'] as List<dynamic>?)
              ?.map((e) => ImpactSuggestion.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      optimizationTips:
          (json['optimizationTips'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mainRole': mainRole,
      'atsScore': atsScore,
      'strengths': strengths,
      'missingSkills': missingSkills,
      'impactSuggestions': impactSuggestions.map((e) => e.toJson()).toList(),
      'optimizationTips': optimizationTips,
    };
  }

  /// Get score interpretation based on ATS score
  String getScoreInterpretation() {
    if (atsScore >= 90) return 'Excellent';
    if (atsScore >= 75) return 'Good';
    if (atsScore >= 60) return 'Fair';
    if (atsScore >= 40) return 'Needs Improvement';
    return 'Poor';
  }
}
