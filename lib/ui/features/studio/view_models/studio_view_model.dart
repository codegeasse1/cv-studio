import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../../data/repositories/studio_repository.dart';
import '../../../../data/services/ai_writer_service.dart';
import '../../../../data/services/docx_generator_service.dart';
import '../../../../data/services/export_service.dart';
import '../../../../data/services/pdf_generator_service.dart';
import '../../../../domain/models/ai_models.dart';
import '../../../../domain/models/ats_models.dart';
import '../../../../domain/models/cover_letter_model.dart';
import '../../../../domain/models/resume_models.dart';
import '../../../../domain/models/template_definition.dart';
import '../../../../domain/use_cases/ats_analyzer.dart';
import '../../../../domain/use_cases/plain_text_exporter.dart';
import '../../../../domain/use_cases/sample_data.dart';

class StudioViewModel extends ChangeNotifier {
  StudioViewModel({
    required StudioRepository repository,
    required PdfGeneratorService pdfService,
    required DocxGeneratorService docxService,
    required AiWriterService aiService,
    required ExportService exportService,
  })  : _repo = repository,
        _pdfService = pdfService,
        _docxService = docxService,
        _aiService = aiService,
        _exportService = exportService;

  final StudioRepository _repo;
  final PdfGeneratorService _pdfService;
  final DocxGeneratorService _docxService;
  final AiWriterService _aiService;
  final ExportService _exportService;

  PdfGeneratorService get pdfService => _pdfService;
  DocxGeneratorService get docxService => _docxService;
  AiWriterService get aiService => _aiService;
  ExportService get exportService => _exportService;

  bool _initialized = false;
  bool get initialized => _initialized;

  List<ResumeDocument> _resumes = [];
  List<ResumeDocument> get resumes => List.unmodifiable(_resumes);

  String _activeResumeId = '';
  ResumeDocument get activeResume {
    for (final r in _resumes) {
      if (r.id == _activeResumeId) return r;
    }
    return _resumes.first;
  }

  List<CoverLetterDocument> _coverLetters = [];
  List<CoverLetterDocument> get coverLetters => List.unmodifiable(_coverLetters);

  CoverLetterDocument get activeCoverLetter {
    for (final l in _coverLetters) {
      if (l.resumeId == activeResume.id) return l;
    }
    if (_coverLetters.isNotEmpty) return _coverLetters.first;
    final created = SampleDataFactory.createSampleCoverLetter(resumeId: activeResume.id);
    _coverLetters.add(created);
    return created;
  }

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  AiSettings _aiSettings = const AiSettings();
  AiSettings get aiSettings => _aiSettings;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  DateTime? _lastSavedAt;
  DateTime? get lastSavedAt => _lastSavedAt;

  Timer? _saveDebounce;

  AtsReport? _cachedAtsReport;
  String _jobDescription = '';
  String get jobDescription => _jobDescription;

  AtsReport get atsReport {
    _cachedAtsReport ??= AtsAnalyzer.analyze(activeResume);
    return _cachedAtsReport!;
  }

  JdMatchResult get jdMatch => AtsAnalyzer.matchJobDescription(activeResume, _jobDescription);

  Future<void> init() async {
    if (_initialized) return;
    _resumes = await _repo.loadResumes();
    if (_resumes.isEmpty) {
      _resumes = [SampleDataFactory.createSampleResume()];
      await _repo.saveResumes(_resumes);
    }

    final savedActive = await _repo.loadActiveResumeId();
    _activeResumeId = _resumes.any((r) => r.id == savedActive) ? savedActive! : _resumes.first.id;

    _coverLetters = await _repo.loadCoverLetters();
    if (_coverLetters.isEmpty) {
      _coverLetters = [SampleDataFactory.createSampleCoverLetter(resumeId: _activeResumeId)];
      await _repo.saveCoverLetters(_coverLetters);
    }

    final modeStr = await _repo.loadThemeMode();
    _themeMode = _parseThemeMode(modeStr);
    _aiSettings = await _repo.loadAiSettings();

    _initialized = true;
    notifyListeners();
  }

  ThemeMode _parseThemeMode(String mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _repo.saveThemeMode(mode.name);
  }

  Future<void> updateAiSettings(AiSettings settings) async {
    _aiSettings = settings;
    notifyListeners();
    await _repo.saveAiSettings(settings);
  }

  void setJobDescription(String text) {
    _jobDescription = text;
    notifyListeners();
  }

  void _scheduleSave() {
    _cachedAtsReport = null;
    _isSaving = true;
    notifyListeners();
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 350), () async {
      await _repo.saveResumes(_resumes);
      await _repo.saveCoverLetters(_coverLetters);
      _isSaving = false;
      _lastSavedAt = DateTime.now();
      notifyListeners();
    });
  }

  Future<void> selectResume(String id) async {
    if (!_resumes.any((r) => r.id == id)) return;
    _activeResumeId = id;
    _cachedAtsReport = null;
    notifyListeners();
    await _repo.saveActiveResumeId(id);
  }

  void updateActiveResume(ResumeDocument updated) {
    final idx = _resumes.indexWhere((r) => r.id == activeResume.id);
    if (idx == -1) return;
    _resumes[idx] = updated.copyWith(updatedAt: DateTime.now());
    _scheduleSave();
  }

  void updateStyle(ResumeStyle style) {
    updateActiveResume(activeResume.copyWith(style: style));
  }

  void applyTemplate(String templateId, {bool applyDefaults = false}) {
    final tpl = TemplateCatalog.byId(templateId);
    final current = activeResume.style;
    final next = applyDefaults
        ? current.copyWith(
            templateId: templateId,
            fontFamily: tpl.recommendedFont,
            accentColorValue: tpl.defaultAccent,
            baseFontSize: tpl.recommendedFontSize,
            marginHorizontal: tpl.recommendedMarginH,
            marginVertical: tpl.recommendedMarginV,
          )
        : current.copyWith(templateId: templateId);
    updateStyle(next);
  }

  void applyCompactOnePagePreset() {
    updateStyle(activeResume.style.copyWith(
      baseFontSize: 8.6,
      lineHeight: 1.22,
      marginHorizontal: 24,
      marginVertical: 20,
      sectionSpacing: 8,
    ));
  }

  Future<ResumeDocument> createResume({required bool fromSample, String? title}) async {
    final doc = fromSample
        ? SampleDataFactory.createSampleResume(title: title ?? 'Software Resume')
        : SampleDataFactory.createBlankResume(title: title ?? 'New Resume');
    _resumes.insert(0, doc);
    _activeResumeId = doc.id;
    _cachedAtsReport = null;
    notifyListeners();
    await _repo.saveResumes(_resumes);
    await _repo.saveActiveResumeId(doc.id);
    return doc;
  }

  Future<void> duplicateResume(String id) async {
    ResumeDocument? orig;
    for (final r in _resumes) {
      if (r.id == id) {
        orig = r;
        break;
      }
    }
    if (orig == null) return;
    final json = orig.toJson();
    json['id'] = SampleDataFactory.newId();
    json['title'] = '${orig.title} (Copy)';
    json['updatedAt'] = DateTime.now().toIso8601String();
    final copy = ResumeDocument.fromJson(json);
    _resumes.insert(0, copy);
    _activeResumeId = copy.id;
    _cachedAtsReport = null;
    notifyListeners();
    await _repo.saveResumes(_resumes);
    await _repo.saveActiveResumeId(copy.id);
  }

  Future<void> renameResume(String id, String newTitle) async {
    final idx = _resumes.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    _resumes[idx] = _resumes[idx].copyWith(title: newTitle, updatedAt: DateTime.now());
    notifyListeners();
    await _repo.saveResumes(_resumes);
  }

  Future<bool> deleteResume(String id) async {
    if (_resumes.length <= 1) return false;
    _resumes.removeWhere((r) => r.id == id);
    if (_activeResumeId == id) {
      _activeResumeId = _resumes.first.id;
      await _repo.saveActiveResumeId(_activeResumeId);
    }
    _cachedAtsReport = null;
    notifyListeners();
    await _repo.saveResumes(_resumes);
    return true;
  }

  void addCustomSection(String title) {
    final secId = 'custom_${SampleDataFactory.newId().substring(0, 8)}';
    final nextCustom = [
      ...activeResume.customSections,
      CustomSection(id: secId, title: title, items: []),
    ];
    final nextOrder = [
      ...activeResume.sectionOrder,
      ResumeSectionMeta(id: secId, type: SectionType.custom, title: title, visible: true),
    ];
    updateActiveResume(activeResume.copyWith(customSections: nextCustom, sectionOrder: nextOrder));
  }

  void removeCustomSection(String sectionId) {
    final nextCustom = activeResume.customSections.where((c) => c.id != sectionId).toList();
    final nextOrder = activeResume.sectionOrder.where((s) => s.id != sectionId).toList();
    updateActiveResume(activeResume.copyWith(customSections: nextCustom, sectionOrder: nextOrder));
  }

  void reorderSections(int oldIndex, int newIndex) {
    final list = [...activeResume.sectionOrder];
    if (newIndex > oldIndex) newIndex -= 1;
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    updateActiveResume(activeResume.copyWith(sectionOrder: list));
  }

  void toggleSectionVisibility(String sectionId) {
    final list = activeResume.sectionOrder
        .map((s) => s.id == sectionId ? s.copyWith(visible: !s.visible) : s)
        .toList();
    updateActiveResume(activeResume.copyWith(sectionOrder: list));
  }

  void renameSection(String sectionId, String newTitle) {
    final list = activeResume.sectionOrder
        .map((s) => s.id == sectionId ? s.copyWith(title: newTitle) : s)
        .toList();
    final customs = activeResume.customSections
        .map((c) => c.id == sectionId ? c.copyWith(title: newTitle) : c)
        .toList();
    updateActiveResume(activeResume.copyWith(sectionOrder: list, customSections: customs));
  }

  void updateActiveCoverLetter(CoverLetterDocument updated) {
    final idx = _coverLetters.indexWhere((l) => l.id == updated.id);
    if (idx == -1) {
      _coverLetters.add(updated.copyWith(updatedAt: DateTime.now()));
    } else {
      _coverLetters[idx] = updated.copyWith(updatedAt: DateTime.now());
    }
    _scheduleSave();
  }

  String exportWorkspaceJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'CV Studio',
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'resumes': _resumes.map((r) => r.toJson()).toList(),
      'coverLetters': _coverLetters.map((l) => l.toJson()).toList(),
    });
  }

  String exportActiveResumeJson() {
    return const JsonEncoder.withIndent('  ').convert(activeResume.toJson());
  }

  Future<int> importFromJsonString(String raw) async {
    final decoded = jsonDecode(raw);
    int importedCount = 0;

    if (decoded is Map && decoded.containsKey('resumes')) {
      final list = decoded['resumes'] as List<dynamic>;
      for (final item in list) {
        final map = Map<String, dynamic>.from(item as Map);
        map['id'] = SampleDataFactory.newId();
        final doc = ResumeDocument.fromJson(map);
        _resumes.insert(0, doc);
        importedCount++;
      }
      if (decoded['coverLetters'] is List) {
        for (final item in (decoded['coverLetters'] as List<dynamic>)) {
          final map = Map<String, dynamic>.from(item as Map);
          map['id'] = SampleDataFactory.newId();
          _coverLetters.add(CoverLetterDocument.fromJson(map));
        }
      }
    } else if (decoded is Map) {
      final map = Map<String, dynamic>.from(decoded);
      map['id'] = SampleDataFactory.newId();
      final doc = ResumeDocument.fromJson(map);
      _resumes.insert(0, doc);
      importedCount = 1;
    } else {
      throw const FormatException('Unrecognized JSON backup format.');
    }

    if (importedCount > 0) {
      _activeResumeId = _resumes.first.id;
      _cachedAtsReport = null;
      await _repo.saveResumes(_resumes);
      await _repo.saveCoverLetters(_coverLetters);
      await _repo.saveActiveResumeId(_activeResumeId);
      notifyListeners();
    }
    return importedCount;
  }

  Future<void> resetAllData() async {
    await _repo.clearAll();
    _resumes = [SampleDataFactory.createSampleResume()];
    _activeResumeId = _resumes.first.id;
    _coverLetters = [SampleDataFactory.createSampleCoverLetter(resumeId: _activeResumeId)];
    _aiSettings = const AiSettings();
    _jobDescription = '';
    _cachedAtsReport = null;
    await _repo.saveResumes(_resumes);
    await _repo.saveCoverLetters(_coverLetters);
    await _repo.saveActiveResumeId(_activeResumeId);
    notifyListeners();
  }

  // Export convenience helpers
  Future<void> shareActivePdf() async {
    final bytes = await _pdfService.generateResumePdf(activeResume);
    final fileName = ExportService.sanitizeFileName(
      activeResume.contact.fullName.isEmpty ? activeResume.title : '${activeResume.contact.fullName}_resume',
      'pdf',
    );
    await _exportService.sharePdf(bytes, fileName);
  }

  Future<void> printActivePdf() async {
    final bytes = await _pdfService.generateResumePdf(activeResume);
    await _exportService.printPdf(
      bytes,
      activeResume.title,
      isLetter: activeResume.style.paperSize == ResumePaperSize.letter,
    );
  }

  Future<void> shareActiveDocx() async {
    final bytes = await _docxService.generateResumeDocx(activeResume);
    final fileName = ExportService.sanitizeFileName(
      activeResume.contact.fullName.isEmpty ? activeResume.title : '${activeResume.contact.fullName}_resume',
      'docx',
    );
    await _exportService.shareBytes(
      bytes: bytes,
      fileName: fileName,
      mimeType: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      subject: activeResume.title,
    );
  }

  Future<void> shareActivePlainText() async {
    final txt = PlainTextExporter.exportResume(activeResume);
    final fileName = ExportService.sanitizeFileName(activeResume.title, 'txt');
    await _exportService.shareTextFile(content: txt, fileName: fileName);
  }

  Future<void> shareActiveJson() async {
    final json = exportActiveResumeJson();
    final fileName = ExportService.sanitizeFileName(activeResume.title, 'json');
    await _exportService.shareTextFile(
      content: json,
      fileName: fileName,
      mimeType: 'application/json',
    );
  }

  Future<void> shareWorkspaceBackup() async {
    final json = exportWorkspaceJson();
    await _exportService.shareTextFile(
      content: json,
      fileName: 'cv_studio_backup.json',
      mimeType: 'application/json',
    );
  }

  Future<void> shareCoverLetterPdf() async {
    final bytes = await _pdfService.generateCoverLetterPdf(activeCoverLetter, activeResume);
    final fileName = ExportService.sanitizeFileName(activeCoverLetter.title, 'pdf');
    await _exportService.sharePdf(bytes, fileName);
  }

  Future<void> shareCoverLetterDocx() async {
    final bytes = await _docxService.generateCoverLetterDocx(activeCoverLetter, activeResume);
    final fileName = ExportService.sanitizeFileName(activeCoverLetter.title, 'docx');
    await _exportService.shareBytes(
      bytes: bytes,
      fileName: fileName,
      mimeType: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      subject: activeCoverLetter.title,
    );
  }

  @override
  void dispose() {
    _saveDebounce?.cancel();
    super.dispose();
  }
}
