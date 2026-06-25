import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:file_detector/services/log_service.dart';

class LogScreen extends StatelessWidget {
  const LogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Pulisci log',
            onPressed: () => context.read<LogService>().clear(),
          ),
        ],
      ),
      body: Consumer<LogService>(
        builder: (context, logService, _) {
          final logs = logService.logs;
          if (logs.isEmpty) {
            return const Center(child: Text('Nessun evento registrato'));
          }
          return ListView.builder(
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final entry = logs[index];
              return ListTile(
                tileColor: (index).floor() % 2 == 0
                    ? const Color.fromARGB(255, 231, 231, 231)
                    : Colors.white,
                dense: true,
                leading: Icon(
                  _iconForLevel(entry.level),
                  size: 18,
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
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
              );
            },
          );
        },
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
