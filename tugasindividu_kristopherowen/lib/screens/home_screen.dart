import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tugasindividu_kristopherowen/models/catatan_model.dart';
import 'package:tugasindividu_kristopherowen/screens/add_note_screen.dart';
import 'package:tugasindividu_kristopherowen/screens/add_course_screen.dart';
import 'package:tugasindividu_kristopherowen/screens/note_detail_screen.dart';
import 'package:tugasindividu_kristopherowen/screens/edit_note_screen.dart';
import 'package:tugasindividu_kristopherowen/services/firebase_service.dart';
import 'package:tugasindividu_kristopherowen/services/theme_manager.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseService _service = FirebaseService();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<Color> _courseColors = [
    const Color(0xFF6B21A8),
    const Color(0xFF16A34A),
    const Color(0xFFD97706),
    const Color(0xFF2563EB),
    const Color(0xFFDB2777),
  ];

  Color _colorForCourse(String courseId) {
    return _courseColors[courseId.hashCode.abs() % _courseColors.length];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _deleteNote(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Catatan'),
        content: const Text('Yakin ingin menghapus catatan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm == true) await _service.deleteNote(id);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark
            ? const Color(0xFF1E1E1E)
            : const Color(0xFF6B21A8),
        foregroundColor: Colors.white,
        title: const Text(
          'Catatan Kuliah',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            tooltip: isDark ? 'Ubah ke Light Mode' : 'Ubah ke Dark Mode',
            onPressed: () {
              ThemeManager.toggleTheme(!isDark);
            },
          ),
          IconButton(
            icon: const Icon(Icons.book_outlined),
            tooltip: 'Kelola Mata Kuliah',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddCourseScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Cari catatan...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: surfaceColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<CatatanModel>>(
              stream: _service.getNotes(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final notes = (snapshot.data ?? []).where((n) {
                  if (_searchQuery.isEmpty) return true;
                  return n.judul.toLowerCase().contains(_searchQuery) ||
                      n.namaMataKuliah.toLowerCase().contains(_searchQuery) ||
                      n.isi.toLowerCase().contains(_searchQuery);
                }).toList();

                if (notes.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.note_alt_outlined,
                          size: 72,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Belum ada catatan',
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    final color = _colorForCourse(note.idMataKuliah);
                    final date = DateFormat('dd MMM yyyy • HH:mm').format(
                      DateTime.fromMillisecondsSinceEpoch(note.waktuDibuat),
                    );
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.menu_book,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        title: Text(
                          note.judul,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              note.namaMataKuliah,
                              style: TextStyle(
                                color: isDark ? Colors.purple[200] : color,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  size: 11,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  date,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (val) {
                            if (val == 'edit') {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EditNoteScreen(note: note),
                                ),
                              );
                            } else if (val == 'delete') {
                              _deleteNote(note.id);
                            }
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit_outlined, size: 18),
                                  SizedBox(width: 8),
                                  Text('Edit'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                    color: Colors.red,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Hapus',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NoteDetailScreen(note: note),
                          ),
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
      floatingActionButton: FloatingActionButton(
        backgroundColor: isDark
            ? const Color(0xFF9333EA)
            : const Color(0xFF6B21A8),
        foregroundColor: Colors.white,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddNoteScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}