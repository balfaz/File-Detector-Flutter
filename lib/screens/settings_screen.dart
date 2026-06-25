import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:file_detector/models/app_settings.dart';
import 'package:file_detector/services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _watchCtrl;
  late TextEditingController _destCtrl;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsService>().settings;
    _watchCtrl = TextEditingController(text: settings.watchFolder);
    _destCtrl = TextEditingController(text: settings.destinationFile);
  }

  @override
  void dispose() {
    _watchCtrl.dispose();
    _destCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickWatchFolder() async {
    final dir = await FilePicker.platform.getDirectoryPath();
    if (dir != null) {
      _watchCtrl.text = dir;
    }
  }

  Future<void> _pickDestinationFile() async {
    final result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.single.path != null) {
      _destCtrl.text = result.files.single.path!;
    }
  }

  Future<void> _save() async {
    final newSettings = AppSettings(
      watchFolder: _watchCtrl.text.trim(),
      destinationFile: _destCtrl.text.trim(),
    );
    await context.read<SettingsService>().save(newSettings);
    setState(() => _saved = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _saved = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Impostazioni')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              style: TextStyle(
                fontFamily: GoogleFonts.spaceMono().fontFamily,
                fontSize: 12,
              ),
              controller: _watchCtrl,
              decoration: InputDecoration(
                labelText: 'Cartella da monitorare',
                hintText: 'es. \\\\IT\\public\\ordini',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.folder_open),
                  onPressed: _pickWatchFolder,
                  tooltip: 'Sfoglia',
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              style: TextStyle(
                fontFamily: GoogleFonts.spaceMono().fontFamily,
                fontSize: 12,
              ),
              controller: _destCtrl,
              decoration: InputDecoration(
                labelText: 'File di destinazione',
                hintText: 'es. \\\\Srv2025\\tsn\\conta\\pencil.txt',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.file_open),
                  onPressed: _pickDestinationFile,
                  tooltip: 'Sfoglia',
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Salva impostazioni'),
            ),
            if (_saved)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Impostazioni salvate con successo',
                  style: TextStyle(color: Colors.green),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
