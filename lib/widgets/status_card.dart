import 'package:flutter/material.dart';

class StatusCard extends StatelessWidget {
  final bool isWatching;
  final String watchFolder;
  final String destinationFile;

  const StatusCard({
    super.key,
    required this.isWatching,
    required this.watchFolder,
    required this.destinationFile,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: isWatching ? Colors.green[100] : Colors.grey[100],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isWatching ? Icons.visibility : Icons.visibility_off,
                  color: isWatching ? Colors.green : Colors.grey,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  isWatching ? 'Monitoraggio attivo' : 'Monitoraggio fermo',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: isWatching ? Colors.green : Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isWatching ? Colors.green : Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _infoRow(Icons.folder_outlined, 'Cartella', watchFolder),
            const SizedBox(height: 4),
            _infoRow(
              Icons.description_outlined,
              'Destinazione',
              destinationFile,
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[700]),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w500)),
        Expanded(
          child: Text(
            value.isEmpty ? '< Non configurato >' : value,
            style: TextStyle(
              color: value.isEmpty ? Colors.red : null,
              fontSize: 13,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
