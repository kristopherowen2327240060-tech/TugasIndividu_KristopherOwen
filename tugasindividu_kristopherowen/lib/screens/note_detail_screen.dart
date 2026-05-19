import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tugasindividu_kristopherowen/models/catatan_model.dart';

class NoteDetailScreen extends StatelessWidget {
  final CatatanModel note;
  const NoteDetailScreen({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    final date = DateFormat(
      'EEEE, dd MMMM yyyy  HH:mm',
    ).format(DateTime.fromMillisecondsSinceEpoch(note.waktuDibuat));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E1E1E)
            : const Color(0xFF6B21A8),
        foregroundColor: Colors.white,
        title: const Text('Detail Catatan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF9333EA)
                    : const Color(0xFF6B21A8),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                note.namaMataKuliah,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              note.judul,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.access_time, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  date,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
            const Divider(height: 24),
            Text(note.isi, style: const TextStyle(fontSize: 15, height: 1.7)),
          ],
        ),
      ),
    );
  }
}