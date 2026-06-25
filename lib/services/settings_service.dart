import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_detector/models/app_settings.dart';

class SettingsService extends ChangeNotifier {
  AppSettings _settings = AppSettings(watchFolder: '', destinationFile: '');

  AppSettings get settings => _settings;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final watchFolder = prefs.getString('watchFolder');
    final destinationFile = prefs.getString('destinationFile');

    if (watchFolder != null && destinationFile != null) {
      _settings = AppSettings(
        watchFolder: watchFolder,
        destinationFile: destinationFile,
      );
      notifyListeners();
      return;
    }

    try {
      final file = File('settings.json');
      if (await file.exists()) {
        final json = jsonDecode(await file.readAsString());
        _settings = AppSettings.fromJson(json);
        await save(_settings);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> save(AppSettings newSettings) async {
    _settings = newSettings;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('watchFolder', newSettings.watchFolder);
    await prefs.setString('destinationFile', newSettings.destinationFile);
    notifyListeners();
  }
}
