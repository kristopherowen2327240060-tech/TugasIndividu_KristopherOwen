import 'package:flutter/material.dart';
import 'package:tugasindividu_kristopherowen/models/catatan_model.dart';
import 'package:tugasindividu_kristopherowen/models/mata_kuliah_model.dart';
import 'package:tugasindividu_kristopherowen/services/firebase_service.dart';

class EditNoteScreen extends StatefulWidget {
  final CatatanModel note;
  const EditNoteScreen({super.key, required this.note});
  @override
  State<EditNoteScreen> createState() => _EditNoteScreenState();
}

class _EditNoteScreenState extends State<EditNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseService _service = FirebaseService();
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  MataKuliahModel? _selectedCourse;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note.judul);
    _contentController = TextEditingController(text: widget.note.isi);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _updateNote() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final updated = widget.note.copyWith(
      idMataKuliah: _selectedCourse?.id ?? widget.note.idMataKuliah,
      namaMataKuliah: _selectedCourse?.name ?? widget.note.namaMataKuliah,
      judul: _titleController.text.trim(),
      isi: _contentController.text.trim(),
    );
    await _service.updateNote(updated);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final inputBgColor = Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surface;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E1E1E)
            : const Color(0xFF6B21A8),
        foregroundColor: Colors.white,
        title: const Text(
          'Edit Catatan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Mata Kuliah',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              StreamBuilder<List<MataKuliahModel>>(
                stream: _service.getCourses(),
                builder: (context, snapshot) {
                  final courses = snapshot.data ?? [];
                  final initial =
                      courses
                          .where((c) => c.id == widget.note.idMataKuliah)
                          .isNotEmpty
                      ? courses.firstWhere(
                          (c) => c.id == widget.note.idMataKuliah,
                        )
                      : null;
                  final selectedCourse = _selectedCourse ?? initial;
                  return DropdownButtonFormField<MataKuliahModel>(
                    value: selectedCourse,
                    isExpanded: true,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: inputBgColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: courses
                        .map(
                          (c) =>
                              DropdownMenuItem(value: c, child: Text(c.name)),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _selectedCourse = v),
                    validator: (value) => value == null ? 'Pilih mata kuliah terlebih dahulu' : null,
                  );
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'Judul Catatan',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: inputBgColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              const Text(
                'Isi Catatan',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _contentController,
                maxLines: 6,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: inputBgColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFF9333EA)
                        : const Color(0xFF6B21A8),
                  ),
                  onPressed: _isLoading ? null : _updateNote,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    _isLoading ? 'Menyimpan...' : 'Simpan Perubahan',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}