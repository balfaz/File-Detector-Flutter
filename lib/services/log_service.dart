import 'package:flutter/foundation.dart';

enum LogLevel { info, warning, error, success }

class LogEntry {
  final DateTime timestamp;
  final String message;
  final LogLevel level;

  LogEntry({
    required this.timestamp,
    required this.message,
    this.level = LogLevel.info,
  });
}

class LogService extends ChangeNotifier {
  final List<LogEntry> _logs = [];

  List<LogEntry> get logs => List.unmodifiable(_logs);

  void add(String message, {LogLevel level = LogLevel.info}) {
    _logs.insert(
      0,
      LogEntry(timestamp: DateTime.now(), message: message, level: level),
    );
    if (_logs.length > 500) {
      _logs.removeLast();
    }
    notifyListeners();
  }

  void clear() {
    _logs.clear();
    notifyListeners();
  }
}
