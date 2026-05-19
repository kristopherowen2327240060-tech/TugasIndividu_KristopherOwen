import 'package:tugasindividu_kristopherowen/models/mata_kuliah_model.dart';
import 'package:flutter/material.dart';
import 'package:tugasindividu_kristopherowen/models/catatan_model.dart';
import 'package:tugasindividu_kristopherowen/services/firebase_service.dart';

class AddNoteScreen extends StatefulWidget {
  const AddNoteScreen({super.key});
  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseService _service = FirebaseService();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  MataKuliahModel? _selectedCourse;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveNote() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCourse == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih mata kuliah terlebih dahulu')),
      );
      return;
    }
    setState(() => _isLoading = true);
    final note = CatatanModel(
      id: '',
      idMataKuliah: _selectedCourse!.id,
      namaMataKuliah: _selectedCourse!.name,
      judul: _titleController.text.trim(),
      isi: _contentController.text.trim(),
      waktuDibuat: DateTime.now().millisecondsSinceEpoch,
    );
    await _service.addNote(note);
    if (mounted) Navigator.pop(context);
  }

  InputDecoration _inputDecoration(String hint, Color fillColor) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: fillColor,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    );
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
          'Tambah Catatan',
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
                  return DropdownButtonFormField<MataKuliahModel>(
                    value: _selectedCourse,
                    isExpanded: true,
                    decoration: _inputDecoration(
                      'Pilih Mata Kuliah',
                      inputBgColor,
                    ),
                    hint: const Text('Pilih Mata Kuliah'),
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
                decoration: _inputDecoration(
                  'Masukkan judul catatan',
                  inputBgColor,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Judul tidak boleh kosong';
                  }
                  if (v.trim().length < 3) {
                    return 'Judul minimal 3 karakter';
                  }
                  return null;
                },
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
                decoration: _inputDecoration(
                  'Tuliskan isi catatan kamu...',
                  inputBgColor,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Isi catatan tidak boleh kosong';
                  }
                  if (v.trim().length < 10) {
                    return 'Isi catatan minimal 10 karakter';
                  }
                  return null;
                },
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
                  onPressed: _isLoading ? null : _saveNote,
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
                    _isLoading ? 'Menyimpan...' : 'Simpan Catatan',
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