import 'dart:io';

class PathResolver {
  static final Map<String, String> _cache = {};

  static Future<String> resolve(String path) async {
    if (!Platform.isWindows) return path;

    final driveMatch = RegExp(r'^([A-Za-z]):\\?').firstMatch(path);
    if (driveMatch == null) return path;

    final driveLetter = '${driveMatch.group(1)}:';
    if (_cache.containsKey(driveLetter)) {
      return path.replaceFirst(RegExp(r'^[A-Za-z]:'), _cache[driveLetter]!);
    }

    try {
      final result = await Process.run(
        'cmd',
        ['/c', 'net', 'use', driveLetter],
      );
      final output = result.stdout.toString();

      final uncMatch =
          RegExp(r'(?:Remote name|Nome remoto)\s+(\\\\\S+)').firstMatch(output);
      if (uncMatch != null) {
        _cache[driveLetter] = uncMatch.group(1)!;
        return path.replaceFirst(RegExp(r'^[A-Za-z]:'), _cache[driveLetter]!);
      }
    } catch (_) {}

    return path;
  }
}
