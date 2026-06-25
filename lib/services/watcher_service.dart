import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:watcher/watcher.dart';
import 'package:file_detector/models/app_settings.dart';
import 'package:file_detector/services/log_service.dart';
import 'package:file_detector/services/processing_service.dart';

class WatcherService extends ChangeNotifier {
  final LogService _logService;

  WatcherService(this._logService);

  DirectoryWatcher? _watcher;
  StreamSubscription? _subscription;
  Timer? _pollTimer;
  String? _pendingFile;
  bool _isProcessing = false;
  bool _isWatching = false;
  String _watchFolder = '';

  String? get pendingFile => _pendingFile;
  bool get isProcessing => _isProcessing;
  bool get isWatching => _isWatching;
  String get watchFolder => _watchFolder;

  void start(String watchFolder) {
    stop();
    _watchFolder = watchFolder;
    try {
      _watcher = DirectoryWatcher(watchFolder);
      _subscription = _watcher!.events.listen((event) {
        if (event.type == ChangeType.ADD) {
          final fileName = p.basename(event.path);
          if (fileName.startsWith('__')) {
            _logService.add('Nuovo ordine rilevato: $fileName');
            _pendingFile = event.path;
            notifyListeners();
          }
        }
      });
      _isWatching = true;
      _logService.add('Monitoraggio avviato su: $watchFolder',
          level: LogLevel.success);
      notifyListeners();
    } catch (e) {
      _isWatching = true;
      _logService.add('Monitoraggio avviato (polling): $e',
          level: LogLevel.warning);
      notifyListeners();
    }

    _startPolling();
  }

  void _startPolling() {
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _pollCheck();
    });
  }

  Future<void> _pollCheck() async {
    if (_pendingFile != null || _isProcessing) return;
    try {
      final dir = Directory(_watchFolder);
      if (!await dir.exists()) return;
      final entries = await dir.list().toList();
      for (final entry in entries) {
        if (entry is File && p.basename(entry.path).startsWith('__')) {
          _logService.add('Nuovo ordine rilevato: ${p.basename(entry.path)}');
          _pendingFile = entry.path;
          notifyListeners();
          break;
        }
      }
    } catch (_) {}
  }

  void stop() {
    _subscription?.cancel();
    _watcher = null;
    _pollTimer?.cancel();
    _pollTimer = null;
    _isWatching = false;
    notifyListeners();
  }

  Future<void> acceptPending(String filePath, AppSettings settings) async {
    if (_isProcessing) return;
    _isProcessing = true;
    _pendingFile = null;
    notifyListeners();

    try {
      await ProcessingService.process(filePath, settings);
      _logService.add('Ordine processato: ${p.basename(filePath)}',
          level: LogLevel.success);
    } catch (e) {
      _logService.add('Errore processamento: $e', level: LogLevel.error);
    }

    _isProcessing = false;
    notifyListeners();
  }

  void ignorePending(String filePath) {
    if (filePath.isEmpty) return;
    _logService.add('Ordine ignorato: ${p.basename(filePath)}',
        level: LogLevel.warning);
    _pendingFile = null;
    notifyListeners();
  }

  Future<void> rescan(String folder, AppSettings settings) async {
    if (_isProcessing) return;
    try {
      final dir = Directory(folder);
      if (!await dir.exists()) {
        _logService.add('Cartella non trovata: $folder', level: LogLevel.error);
        return;
      }
      final entries = await dir.list().toList();
      final pending = entries
          .whereType<File>()
          .where((f) => p.basename(f.path).startsWith('__'))
          .toList();

      if (pending.isEmpty) {
        _logService.add('Nessun ordine in attesa trovato',
            level: LogLevel.info);
        return;
      }

      _logService.add('Trovati ${pending.length} ordini in attesa',
          level: LogLevel.info);

      for (final file in pending) {
        if (!_isWatching) break;
        try {
          await ProcessingService.process(file.path, settings);
          _logService.add('Ordine processato: ${p.basename(file.path)}',
              level: LogLevel.success);
        } catch (e) {
          _logService.add(
              'Errore processamento ${p.basename(file.path)}: $e',
              level: LogLevel.error);
        }
      }
    } catch (e) {
      _logService.add('Errore scansione: $e', level: LogLevel.error);
    }
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
