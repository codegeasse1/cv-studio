import '../../domain/models/ai_models.dart';
import '../../domain/models/cover_letter_model.dart';
import '../../domain/models/resume_models.dart';
import '../services/local_storage_service.dart';

class StudioRepository {
  StudioRepository({required LocalStorageService storage}) : _storage = storage;

  final LocalStorageService _storage;

  Future<List<ResumeDocument>> loadResumes() => _storage.loadResumes();
  Future<void> saveResumes(List<ResumeDocument> resumes) => _storage.saveResumes(resumes);

  Future<String?> loadActiveResumeId() => _storage.loadActiveResumeId();
  Future<void> saveActiveResumeId(String id) => _storage.saveActiveResumeId(id);

  Future<List<CoverLetterDocument>> loadCoverLetters() => _storage.loadCoverLetters();
  Future<void> saveCoverLetters(List<CoverLetterDocument> letters) => _storage.saveCoverLetters(letters);

  Future<String> loadThemeMode() => _storage.loadThemeMode();
  Future<void> saveThemeMode(String mode) => _storage.saveThemeMode(mode);

  Future<AiSettings> loadAiSettings() => _storage.loadAiSettings();
  Future<void> saveAiSettings(AiSettings settings) => _storage.saveAiSettings(settings);

  Future<void> clearAll() => _storage.clearAll();
}
