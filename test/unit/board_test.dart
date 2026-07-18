import 'package:flutter_test/flutter_test.dart';
import 'package:plan_app/models/board.dart';
import 'package:plan_app/models/board_card.dart';

void main() {
  test('Board serializes symmetrically', () {
    final board = Board(
      id: 'b1',
      name: 'Sprint',
      code: 'ABC123',
      ownerUid: 'u1',
      memberUids: const ['u1', 'u2'],
      createdAt: DateTime(2026, 1, 1),
    );
    final restored = Board.fromMap('b1', board.toMap());
    expect(restored.name, 'Sprint');
    expect(restored.code, 'ABC123');
    expect(restored.memberUids, ['u1', 'u2']);
  });

  test('BoardCard copyWith moves column and order', () {
    final card = BoardCard(
      id: 'c1', title: 'T', description: '', columnId: 'col1',
      order: 0, labelColorIndex: 1, createdBy: 'u1',
      createdAt: DateTime(2026, 1, 1),
    );
    final moved = card.copyWith(columnId: 'col2', order: 3);
    expect(moved.columnId, 'col2');
    expect(moved.order, 3);
    expect(moved.title, 'T');
  });
}
