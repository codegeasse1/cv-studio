import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/ai_models.dart';
import '../../domain/models/cover_letter_model.dart';
import '../../domain/models/resume_models.dart';

class LocalStorageService {
  static const String _resumesKey = 'cv_studio_resumes_v1';
  static const String _activeResumeIdKey = 'cv_studio_active_resume_id_v1';
  static const String _coverLettersKey = 'cv_studio_cover_letters_v1';
  static const String _themeModeKey = 'cv_studio_theme_mode_v1';
  static const String _aiSettingsKey = 'cv_studio_ai_settings_v1';

  Future<List<ResumeDocument>> loadResumes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_resumesKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => ResumeDocument.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveResumes(List<ResumeDocument> resumes) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(resumes.map((r) => r.toJson()).toList());
    await prefs.setString(_resumesKey, encoded);
  }

  Future<String?> loadActiveResumeId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_activeResumeIdKey);
  }

  Future<void> saveActiveResumeId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeResumeIdKey, id);
  }

  Future<List<CoverLetterDocument>> loadCoverLetters() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_coverLettersKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => CoverLetterDocument.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCoverLetters(List<CoverLetterDocument> letters) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(letters.map((l) => l.toJson()).toList());
    await prefs.setString(_coverLettersKey, encoded);
  }

  Future<String> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_themeModeKey) ?? 'system';
  }

  Future<void> saveThemeMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode);
  }

  Future<AiSettings> loadAiSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_aiSettingsKey);
    if (raw == null || raw.isEmpty) return const AiSettings();
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return AiSettings.fromJson(decoded);
    } catch (_) {
      return const AiSettings();
    }
  }

  Future<void> saveAiSettings(AiSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_aiSettingsKey, jsonEncode(settings.toJson()));
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_resumesKey);
    await prefs.remove(_activeResumeIdKey);
    await prefs.remove(_coverLettersKey);
    await prefs.remove(_aiSettingsKey);
  }
}
