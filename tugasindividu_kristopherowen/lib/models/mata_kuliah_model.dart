class MataKuliahModel {
  final String id;
  final String name;
  final String dosen;

  MataKuliahModel({required this.id, required this.name, required this.dosen});

  factory MataKuliahModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return MataKuliahModel(
      id: id,
      name: map['nama'] ?? '',
      dosen: map['dosen'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'nama': name, 'dosen': dosen};
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MataKuliahModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}