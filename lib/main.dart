import 'package:flutter/material.dart';
import 'data/repositories/studio_repository.dart';
import 'data/services/ai_writer_service.dart';
import 'data/services/docx_generator_service.dart';
import 'data/services/export_service.dart';
import 'data/services/local_storage_service.dart';
import 'data/services/pdf_generator_service.dart';
import 'ui/core/app_theme.dart';
import 'ui/features/studio/view_models/studio_view_model.dart';
import 'ui/features/studio/views/studio_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = LocalStorageService();
  final repository = StudioRepository(storage: storage);
  final viewModel = StudioViewModel(
    repository: repository,
    pdfService: PdfGeneratorService(),
    docxService: DocxGeneratorService(),
    aiService: AiWriterService(),
    exportService: ExportService(),
  )..init();

  runApp(CvStudioApp(viewModel: viewModel));
}

class CvStudioApp extends StatelessWidget {
  const CvStudioApp({super.key, required this.viewModel});
  final StudioViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => MaterialApp(
        title: 'CV Studio — ATS Resume Builder',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: viewModel.themeMode,
        home: StudioShell(viewModel: viewModel),
      ),
    );
  }
}
