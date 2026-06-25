import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:file_detector/models/app_settings.dart';

class ProcessingService {
  static Future<void> process(String filePath, AppSettings settings) async {
    final file = File(filePath);
    final lines = await file.readAsLines();

    final filtered = lines.length > 5 ? lines.skip(5) : <String>[];
    await File(settings.destinationFile).writeAsString(filtered.join('\n'));

    final filename = p.basename(filePath);
    if (filename.startsWith('__')) {
      final renamed = filename.substring(2);
      final newPath = p.join(p.dirname(filePath), renamed);
      await file.rename(newPath);
    }
  }
}
