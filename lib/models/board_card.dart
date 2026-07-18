/// Una tarjeta dentro de una columna.
class BoardCard {
  final String id;
  final String title;
  final String description;
  final String columnId;
  final int order;
  final int labelColorIndex;
  final String createdBy;
  final DateTime createdAt;

  const BoardCard({
    required this.id,
    required this.title,
    required this.description,
    required this.columnId,
    required this.order,
    required this.labelColorIndex,
    required this.createdBy,
    required this.createdAt,
  });

  factory BoardCard.fromMap(String id, Map<String, dynamic> map) => BoardCard(
        id: id,
        title: map['title'] as String? ?? '',
        description: map['description'] as String? ?? '',
        columnId: map['columnId'] as String? ?? '',
        order: (map['order'] as num? ?? 0).toInt(),
        labelColorIndex: (map['labelColorIndex'] as num? ?? 0).toInt(),
        createdBy: map['createdBy'] as String? ?? '',
        createdAt:
            DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'columnId': columnId,
        'order': order,
        'labelColorIndex': labelColorIndex,
        'createdBy': createdBy,
        'createdAt': createdAt.toIso8601String(),
      };

  BoardCard copyWith({String? columnId, int? order}) => BoardCard(
        id: id,
        title: title,
        description: description,
        columnId: columnId ?? this.columnId,
        order: order ?? this.order,
        labelColorIndex: labelColorIndex,
        createdBy: createdBy,
        createdAt: createdAt,
      );
}
