import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';
import 'package:file_detector/services/settings_service.dart';
import 'package:file_detector/services/log_service.dart';
import 'package:file_detector/services/watcher_service.dart';
import 'package:file_detector/services/tray_service.dart';
import 'package:file_detector/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await windowManager.ensureInitialized();
  await windowManager.setPreventClose(true);

  const width = 400.0;
  const height = 600.0;

  final windowOptions = WindowOptions(
    size: const Size(width, height),
    center: true,
    title: 'File Detector',
    skipTaskbar: true,
    alwaysOnTop: false,
    maximumSize: Size(width, height),
    fullScreen: false,
  );

  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  final settingsService = SettingsService();
  await settingsService.load();

  final logService = LogService();
  final watcherService = WatcherService(logService);
  final trayService = TrayService();

  await trayService.initialize(
    onShow: () {},
    onExit: () async {
      watcherService.stop();
      await trayService.updateTooltip('');
      exit(0);
    },
    onRescan: () {
      final folder = settingsService.settings.watchFolder;
      if (folder.isNotEmpty) {
        watcherService.rescan(folder, settingsService.settings);
      }
    },
  );

  if (settingsService.settings.watchFolder.isNotEmpty) {
    watcherService.start(settingsService.settings.watchFolder);
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsService),
        ChangeNotifierProvider.value(value: logService),
        ChangeNotifierProvider.value(value: watcherService),
        Provider.value(value: trayService),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'File Detector',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
