/// Una columna dentro de un tablero (p. ej. "Por hacer", "En curso", "Hecho").
class BoardColumn {
  final String id;
  final String name;
  final int order;

  const BoardColumn({required this.id, required this.name, required this.order});

  factory BoardColumn.fromMap(String id, Map<String, dynamic> map) => BoardColumn(
        id: id,
        name: map['name'] as String? ?? '',
        order: (map['order'] as num? ?? 0).toInt(),
      );

  Map<String, dynamic> toMap() => {'name': name, 'order': order};
}
