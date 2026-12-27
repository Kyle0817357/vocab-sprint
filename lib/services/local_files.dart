import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class LocalFiles {
  const LocalFiles();

  Future<String?> saveText({
    required String filename,
    required String content,
    List<String> allowedExtensions = const ['csv', 'json', 'txt'],
  }) async {
    return saveBytes(
      filename: filename,
      bytes: Uint8List.fromList(utf8.encode(content)),
      allowedExtensions: allowedExtensions,
    );
  }

  Future<String?> saveBytes({
    required String filename,
    required Uint8List bytes,
    List<String> allowedExtensions = const ['pdf', 'csv', 'json'],
  }) async {
    try {
      final saved = await FilePicker.saveFile(
        fileName: filename,
        bytes: bytes,
      );
      if (saved != null) {
        try {
          return saved.toFilePath();
        } catch (_) {
          return saved.toString();
        }
      }
    } catch (_) {
      // Fall back to the app documents directory when the platform picker
      // cannot complete a save dialog (common in tests and some Linux hosts).
    }
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, filename));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<({String name, String content})?> pickText({
    List<String> allowedExtensions = const ['csv', 'tsv', 'json', 'txt'],
  }) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    var content = utf8.decode(bytes, allowMalformed: true);
    return (name: file.name, content: content);
  }
}
