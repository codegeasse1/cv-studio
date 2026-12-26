import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class ExportService {
  static String sanitizeFileName(String raw, String ext) {
    final cleaned = raw
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final base = cleaned.isEmpty ? 'resume' : cleaned;
    return '$base.$ext';
  }

  Future<void> sharePdf(Uint8List bytes, String fileName) async {
    await Printing.sharePdf(bytes: bytes, filename: fileName);
  }

  Future<void> printPdf(Uint8List bytes, String jobName, {bool isLetter = false}) async {
    await Printing.layoutPdf(
      name: jobName,
      format: isLetter ? PdfPageFormat.letter : PdfPageFormat.a4,
      onLayout: (_) async => bytes,
    );
  }

  Future<void> shareBytes({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    String? subject,
  }) async {
    final xFile = XFile.fromData(bytes, name: fileName, mimeType: mimeType);
    await Share.shareXFiles([xFile], subject: subject ?? fileName);
  }

  Future<void> shareTextFile({
    required String content,
    required String fileName,
    String mimeType = 'text/plain',
  }) async {
    final bytes = Uint8List.fromList(utf8.encode(content));
    await shareBytes(bytes: bytes, fileName: fileName, mimeType: mimeType);
  }

  Future<String?> pickJsonFileContent() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final bytes = result.files.first.bytes;
    if (bytes == null) return null;
    return utf8.decode(bytes);
  }
}
