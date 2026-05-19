import 'package:firebase_database/firebase_database.dart';
import 'package:tugasindividu_kristopherowen/models/catatan_model.dart';
import 'package:tugasindividu_kristopherowen/models/mata_kuliah_model.dart';

class FirebaseService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  Stream<List<MataKuliahModel>> getCourses() {
    return _db.child('courses').onValue.map((event) {
      final raw = event.snapshot.value;
      if (raw == null) return [];
      if (raw is Map<dynamic, dynamic>) {
        return raw.entries
            .map(
              (e) => MataKuliahModel.fromMap(
                e.key.toString(),
                e.value as Map<dynamic, dynamic>,
              ),
            )
            .toList();
      }
      if (raw is List) {
        return raw
            .asMap()
            .entries
            .where((e) => e.value is Map<dynamic, dynamic>)
            .map(
              (e) => MataKuliahModel.fromMap(
                e.key.toString(),
                e.value as Map<dynamic, dynamic>,
              ),
            )
            .toList();
      }
      return [];
    });
  }

  Future<void> addCourse(MataKuliahModel course) async {
    await _db.child('courses').push().set(course.toMap());
  }

  Future<void> deleteCourse(String id) async {
    await _db.child('courses').child(id).remove();
  }

  Stream<List<CatatanModel>> getNotes() {
    return _db.child('notes').onValue.map((event) {
      final raw = event.snapshot.value;
      if (raw == null) return [];
      final list = <CatatanModel>[];
      if (raw is Map<dynamic, dynamic>) {
        list.addAll(
          raw.entries.map(
            (e) => CatatanModel.fromMap(
              e.key.toString(),
              e.value as Map<dynamic, dynamic>,
            ),
          ),
        );
      } else if (raw is List) {
        list.addAll(
          raw.asMap().entries.where((e) => e.value is Map<dynamic, dynamic>).map(
                (e) => CatatanModel.fromMap(
                  e.key.toString(),
                  e.value as Map<dynamic, dynamic>,
                ),
              ),
        );
      }
      list.sort((a, b) => b.waktuDibuat.compareTo(a.waktuDibuat));
      return list;
    });
  }

  Future<void> addNote(CatatanModel note) async {
    await _db.child('notes').push().set(note.toMap());
  }

  Future<void> updateNote(CatatanModel note) async {
    await _db.child('notes').child(note.id).update(note.toMap());
  }

  Future<void> deleteNote(String id) async {
    await _db.child('notes').child(id).remove();
  }
}