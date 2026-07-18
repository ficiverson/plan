/// Un tablero kanban compartido entre varios usuarios.
class Board {
  final String id;
  final String name;
  final String code; // código de invitación, como los grupos de Share
  final String ownerUid;
  final List<String> memberUids;
  final DateTime createdAt;

  const Board({
    required this.id,
    required this.name,
    required this.code,
    required this.ownerUid,
    required this.memberUids,
    required this.createdAt,
  });

  factory Board.fromMap(String id, Map<String, dynamic> map) => Board(
        id: id,
        name: map['name'] as String? ?? '',
        code: map['code'] as String? ?? '',
        ownerUid: map['ownerUid'] as String? ?? '',
        memberUids: List<String>.from(map['memberUids'] as List? ?? const []),
        createdAt:
            DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'code': code,
        'ownerUid': ownerUid,
        'memberUids': memberUids,
        'createdAt': createdAt.toIso8601String(),
      };
}
