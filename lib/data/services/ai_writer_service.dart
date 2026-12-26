import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/models/ai_models.dart';
import '../../domain/models/resume_models.dart';

class AiWriterService {
  Future<String> _complete(AiSettings settings, String prompt) async {
    if (!settings.isConfigured) {
      throw StateError('Add your API key in Settings → AI Writer to use AI features.');
    }

    if (settings.provider == AiProvider.gemini) {
      final base = settings.baseUrl.replaceAll(RegExp(r'/$'), '');
      final uri = Uri.parse(
        '$base/models/${settings.model.trim()}:generateContent?key=${Uri.encodeQueryComponent(settings.apiKey.trim())}',
      );
      final resp = await http
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': prompt},
                  ],
                },
              ],
              'generationConfig': {'temperature': 0.5, 'maxOutputTokens': 600},
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw StateError('Gemini API error (${resp.statusCode}): ${_extractError(resp.body)}');
      }
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final candidates = data['candidates'] as List<dynamic>? ?? [];
      if (candidates.isEmpty) {
        throw StateError('AI returned an empty response. Please try again.');
      }
      final content = (candidates.first as Map<String, dynamic>)['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List<dynamic>? ?? [];
      final text = parts.map((p) => (p as Map<String, dynamic>)['text']?.toString() ?? '').join().trim();
      if (text.isEmpty) throw StateError('AI response had no text.');
      return text;
    }

    // OpenAI-compatible chat completions endpoint
    final base = settings.baseUrl.replaceAll(RegExp(r'/$'), '');
    final uri = Uri.parse('$base/chat/completions');
    final resp = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${settings.apiKey.trim()}',
          },
          body: jsonEncode({
            'model': settings.model.trim(),
            'temperature': 0.5,
            'max_tokens': 600,
            'messages': [
              {
                'role': 'system',
                'content': 'You are an expert ATS resume writer. Output only the requested text with zero preamble.',
              },
              {'role': 'user', 'content': prompt},
            ],
          }),
        )
        .timeout(const Duration(seconds: 30));

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw StateError('API error (${resp.statusCode}): ${_extractError(resp.body)}');
    }
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final choices = data['choices'] as List<dynamic>? ?? [];
    if (choices.isEmpty) throw StateError('AI returned an empty response.');
    final message = (choices.first as Map<String, dynamic>)['message'] as Map<String, dynamic>?;
    final text = message?['content']?.toString().trim() ?? '';
    if (text.isEmpty) throw StateError('AI response had no text.');
    return text;
  }

  String _extractError(String body) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final err = json['error'];
      if (err is Map && err['message'] != null) return err['message'].toString();
      if (err is String) return err;
    } catch (_) {}
    return body.length > 160 ? '${body.substring(0, 160)}...' : body;
  }

  Future<String> testConnection(AiSettings settings) {
    return _complete(settings, 'Reply with exactly: OK');
  }

  Future<String> rewriteBullet(
    AiSettings settings,
    String bullet, {
    String roleContext = '',
  }) {
    final prompt = '''Rewrite this resume bullet point to be ATS-friendly, concise (14-26 words), starting with a strong action verb, and highlighting measurable impact where truthful. Return ONLY the rewritten bullet without a leading bullet symbol or quotes.
Role context: $roleContext
Original bullet: $bullet''';
    return _complete(settings, prompt);
  }

  Future<String> generateSummary(AiSettings settings, ResumeDocument doc) {
    final roles = doc.experience.take(3).map((e) => '${e.role} at ${e.company}').join('; ');
    final skills = doc.skills.expand((g) => g.items).take(14).join(', ');
    final prompt = '''Write a sharp, ATS-friendly 2-3 sentence professional resume summary (55-85 words) in implied first person (no "I", "my", or "me"). Return ONLY the paragraph.
Target headline: ${doc.contact.headline}
Recent roles: $roles
Key skills: $skills''';
    return _complete(settings, prompt);
  }

  Future<String> draftCoverLetter(
    AiSettings settings, {
    required ResumeDocument doc,
    required String companyName,
    required String roleTitle,
    String jobDescription = '',
  }) {
    final topBullets = doc.experience
        .expand((e) => e.bullets.take(2))
        .where((b) => b.trim().isNotEmpty)
        .take(5)
        .join('\n- ');
    final prompt = '''Write the body paragraphs (3 concise paragraphs, 180-260 words total) of a tailored, confident, human-sounding cover letter. Do NOT include header, date, salutation, or closing signature — ONLY the body paragraphs separated by blank lines.
Candidate: ${doc.contact.fullName} (${doc.contact.headline})
Target Company: $companyName
Target Role: $roleTitle
Top Achievements:
- $topBullets
Job Description excerpt: ${jobDescription.length > 900 ? jobDescription.substring(0, 900) : jobDescription}''';
    return _complete(settings, prompt);
  }
}
