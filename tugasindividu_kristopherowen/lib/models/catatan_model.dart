class CatatanModel {
  final String id;
  final String idMataKuliah;
  final String namaMataKuliah;
  final String judul;
  final String isi;
  final int waktuDibuat;

  CatatanModel({
    required this.id,
    required this.idMataKuliah,
    required this.namaMataKuliah,
    required this.judul,
    required this.isi,
    required this.waktuDibuat,
  });

  factory CatatanModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return CatatanModel(
      id: id,
      idMataKuliah: map['idMataKuliah'] ?? '',
      namaMataKuliah: map['namaMataKuliah'] ?? '',
      judul: map['judul'] ?? '',
      isi: map['isi'] ?? '',
      waktuDibuat: map['waktuDibuat'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'idMataKuliah': idMataKuliah,
      'namaMataKuliah': namaMataKuliah,
      'judul': judul,
      'isi': isi,
      'waktuDibuat': waktuDibuat,
    };
  }

  CatatanModel copyWith({
    String? idMataKuliah,
    String? namaMataKuliah,
    String? judul,
    String? isi,
  }) {
    return CatatanModel(
      id: id,
      idMataKuliah: idMataKuliah ?? this.idMataKuliah,
      namaMataKuliah: namaMataKuliah ?? this.namaMataKuliah,
      judul: judul ?? this.judul,
      isi: isi ?? this.isi,
      waktuDibuat: this.waktuDibuat,
    );
  }
}