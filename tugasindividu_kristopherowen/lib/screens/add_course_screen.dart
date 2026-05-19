import 'package:flutter/material.dart';
import 'package:tugasindividu_kristopherowen/models/mata_kuliah_model.dart';
import 'package:tugasindividu_kristopherowen/services/firebase_service.dart';

class AddCourseScreen extends StatefulWidget {
  const AddCourseScreen({super.key});
  @override
  State<AddCourseScreen> createState() => _AddCourseScreenState();
}

class _AddCourseScreenState extends State<AddCourseScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseService _service = FirebaseService();
  final _nameController = TextEditingController();
  final _lecturerController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _lecturerController.dispose();
    super.dispose();
  }

  void _addCourse() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final course = MataKuliahModel(
      id: '',
      name: _nameController.text.trim(),
      dosen: _lecturerController.text.trim(),
    );
    await _service.addCourse(course);
    _nameController.clear();
    _lecturerController.clear();
    setState(() => _isLoading = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mata kuliah berhasil ditambahkan')),
      );
    }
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
          'Kelola Mata Kuliah',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nama Mata Kuliah',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: 'Nama mata kuliah',
                      filled: true,
                      fillColor: inputBgColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Nama Dosen',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _lecturerController,
                    decoration: InputDecoration(
                      hintText: 'Nama Dosen',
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
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor:
                            Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF9333EA)
                            : const Color(0xFF6B21A8),
                      ),
                      onPressed: _isLoading ? null : _addCourse,
                      icon: const Icon(Icons.add),
                      label: Text(
                        _isLoading ? 'Menyimpan...' : 'Tambah Mata Kuliah',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: StreamBuilder<List<MataKuliahModel>>(
              stream: _service.getCourses(),
              builder: (context, snapshot) {
                final courses = snapshot.data ?? [];
                if (courses.isEmpty) {
                  return const Center(child: Text('Belum ada mata kuliah'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: courses.length,
                  itemBuilder: (_, i) {
                    final c = courses[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF9333EA)
                              : const Color(0xFF6B21A8),
                          child: const Icon(
                            Icons.school,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        title: Text(
                          c.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(c.dosen),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          onPressed: () => _service.deleteCourse(c.id),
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
}