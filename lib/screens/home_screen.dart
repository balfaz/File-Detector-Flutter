import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:screen_retriever/screen_retriever.dart';
import 'package:window_manager/window_manager.dart';
import 'package:file_detector/services/settings_service.dart';
import 'package:file_detector/services/log_service.dart';
import 'package:file_detector/services/watcher_service.dart';
import 'package:file_detector/services/tray_service.dart';
import 'package:file_detector/widgets/status_card.dart';
import 'package:file_detector/screens/settings_screen.dart';
import 'package:file_detector/screens/log_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with WindowListener, ScreenListener {
  bool _dialogVisible = false;

  void _init() async {
    setState(() {});
  }

  @override
  void initState() {
    screenRetriever.addListener(this);
    super.initState();
    _init();
    windowManager.addListener(this);
    final watcher = context.read<WatcherService>();
    watcher.addListener(_onWatcherChanged);
  }

  @override
  void dispose() {
    screenRetriever.removeListener(this);
    windowManager.removeListener(this);
    context.read<WatcherService>().removeListener(_onWatcherChanged);
    super.dispose();
  }

  void _onWatcherChanged() {
    final watcher = context.read<WatcherService>();
    final pending = watcher.pendingFile;
    if (pending != null && !_dialogVisible) {
      _handleNewFile(pending);
    }
  }

  void _handleNewFile(String path) async {
    _dialogVisible = true;
    await windowManager.show();
    await windowManager.focus();
    if (!mounted) {
      _dialogVisible = false;
      return;
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.notification_important, color: Colors.blue),
            SizedBox(width: 8),
            Text(
              'Nuovo ordine rilevato',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
          ],
        ),
        content: Text(
          path,
          style: TextStyle(
            fontFamily: GoogleFonts.spaceMono().fontFamily,
            fontSize: 12,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              context.read<WatcherService>().ignorePending(path);
              Navigator.pop(ctx);
            },
            child: const Text('Ignora'),
          ),
          FilledButton.icon(
            onPressed: () {
              final settings = context.read<SettingsService>().settings;
              context.read<WatcherService>().acceptPending(path, settings);
              Navigator.pop(ctx);
            },
            icon: const Icon(Icons.check, size: 18),
            label: const Text('Procedi'),
          ),
        ],
      ),
    ).then((_) {
      _dialogVisible = false;
    });
  }

  void _startWatcher() {
    final settings = context.read<SettingsService>().settings;
    if (settings.watchFolder.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Configura prima la cartella nelle impostazioni'),
        ),
      );
      return;
    }
    context.read<WatcherService>().start(settings.watchFolder);
  }

  @override
  void onWindowMinimize() async {
    final tray = context.read<TrayService>();
    await windowManager.setSkipTaskbar(true);
    await windowManager.hide();
    tray.updateTooltip('File Detector - In esecuzione');
  }

  @override
  void onWindowClose() async {
    final tray = context.read<TrayService>();
    await windowManager.setSkipTaskbar(true);
    await windowManager.hide();
    tray.updateTooltip('File Detector - In esecuzione');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('File Detector'),
        actions: [
          IconButton(
            icon: Icon(Icons.settings, color: Colors.grey[700]),
            tooltip: 'Impostazioni',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Consumer2<WatcherService, SettingsService>(
            builder: (context, watcher, settings, _) {
              return StatusCard(
                isWatching: watcher.isWatching,
                watchFolder: settings.settings.watchFolder,
                destinationFile: settings.settings.destinationFile,
              );
            },
          ),
          Consumer<WatcherService>(
            builder: (context, watcher, _) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    FilledButton.icon(
                      onPressed: watcher.isWatching
                          ? watcher.stop
                          : _startWatcher,
                      icon: Icon(
                        watcher.isWatching ? Icons.stop : Icons.play_arrow,
                        size: 18,
                      ),
                      label: Text(watcher.isWatching ? 'Ferma' : 'Avvia'),
                      style: FilledButton.styleFrom(
                        backgroundColor: watcher.isWatching
                            ? Colors.red
                            : Colors.green,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(Icons.history, size: 16),
                SizedBox(width: 8),
                Text(
                  'Eventi recenti',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<LogService>(
              builder: (context, logService, _) {
                final logs = logService.logs.take(20).toList();
                if (logs.isEmpty) {
                  return Center(
                    child: Text(
                      'Nessun evento',
                      style: TextStyle(
                        color: Colors.grey,
                        fontFamily: GoogleFonts.spaceMono().fontFamily,
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: logs.length + 1,
                  itemBuilder: (context, index) {
                    if (index == logs.length) {
                      return Padding(
                        padding: const EdgeInsets.all(12),
                        child: Center(
                          child: TextButton(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LogScreen(),
                              ),
                            ),
                            child: const Text('Vedi tutti i log'),
                          ),
                        ),
                      );
                    }
                    final entry = logs[index];
                    return ListTile(
                      tileColor: (index).floor() % 2 == 0
                          ? const Color.fromARGB(255, 231, 231, 231)
                          : Colors.white,
                      dense: true,
                      leading: Icon(
                        _iconForLevel(entry.level),
                        size: 16,
                        color: _colorForLevel(entry.level),
                      ),
                      title: Text(
                        entry.message,
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: GoogleFonts.spaceMono().fontFamily,
                        ),
                      ),
                      trailing: Text(
                        _formatTime(entry.timestamp),
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconForLevel(LogLevel level) {
    return switch (level) {
      LogLevel.success => Icons.check_circle_outline,
      LogLevel.warning => Icons.warning_amber_outlined,
      LogLevel.error => Icons.error_outline,
      LogLevel.info => Icons.info_outline,
    };
  }

  Color _colorForLevel(LogLevel level) {
    return switch (level) {
      LogLevel.success => Colors.green,
      LogLevel.warning => Colors.orange,
      LogLevel.error => Colors.red,
      LogLevel.info => Colors.blue,
    };
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}
