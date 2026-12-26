enum AiProvider { gemini, openaiCompatible }

extension AiProviderX on AiProvider {
  String get label => this == AiProvider.gemini ? 'Google Gemini API' : 'OpenAI-Compatible API';

  String get defaultModel => this == AiProvider.gemini ? 'gemini-2.0-flash' : 'gpt-4o-mini';

  String get defaultBaseUrl => this == AiProvider.gemini
      ? 'https://generativelanguage.googleapis.com/v1beta'
      : 'https://api.openai.com/v1';

  static AiProvider fromName(String? name) {
    return name == AiProvider.openaiCompatible.name ? AiProvider.openaiCompatible : AiProvider.gemini;
  }
}

class AiSettings {
  final AiProvider provider;
  final String apiKey;
  final String model;
  final String baseUrl;

  const AiSettings({
    this.provider = AiProvider.gemini,
    this.apiKey = '',
    this.model = 'gemini-2.0-flash',
    this.baseUrl = 'https://generativelanguage.googleapis.com/v1beta',
  });

  bool get isConfigured => apiKey.trim().isNotEmpty;

  AiSettings copyWith({
    AiProvider? provider,
    String? apiKey,
    String? model,
    String? baseUrl,
  }) =>
      AiSettings(
        provider: provider ?? this.provider,
        apiKey: apiKey ?? this.apiKey,
        model: model ?? this.model,
        baseUrl: baseUrl ?? this.baseUrl,
      );

  Map<String, dynamic> toJson() => {
        'provider': provider.name,
        'apiKey': apiKey,
        'model': model,
        'baseUrl': baseUrl,
      };

  factory AiSettings.fromJson(Map<String, dynamic> json) {
    final provider = AiProviderX.fromName(json['provider'] as String?);
    return AiSettings(
      provider: provider,
      apiKey: json['apiKey'] as String? ?? '',
      model: (json['model'] as String?)?.trim().isNotEmpty == true
          ? (json['model'] as String).trim()
          : provider.defaultModel,
      baseUrl: (json['baseUrl'] as String?)?.trim().isNotEmpty == true
          ? (json['baseUrl'] as String).trim()
          : provider.defaultBaseUrl,
    );
  }
}
