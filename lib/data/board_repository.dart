import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:plan_app/models/board.dart';
import 'package:plan_app/models/board_card.dart';
import 'package:plan_app/models/board_column.dart';
import 'package:uuid/uuid.dart';

/// Acceso a Firestore: boards/{id}, boards/{id}/columns, boards/{id}/cards.
class BoardRepository {
  BoardRepository._();
  static final BoardRepository instance = BoardRepository._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  CollectionReference<Map<String, dynamic>> get _boards =>
      _db.collection('boards');

  Stream<List<Board>> watchBoards(String uid) => _boards
      .where('memberUids', arrayContains: uid)
      .snapshots()
      .map((snap) =>
          snap.docs.map((d) => Board.fromMap(d.id, d.data())).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  Future<Board> createBoard(String name, String ownerUid) async {
    final code = _inviteCode();
    final board = Board(
      id: _uuid.v4(),
      name: name,
      code: code,
      ownerUid: ownerUid,
      memberUids: [ownerUid],
      createdAt: DateTime.now(),
    );
    await _boards.doc(board.id).set(board.toMap());
    // Columnas por defecto, estilo kanban clásico.
    const defaults = ['Por hacer', 'En curso', 'Hecho'];
    for (var i = 0; i < defaults.length; i++) {
      await _boards
          .doc(board.id)
          .collection('columns')
          .doc(_uuid.v4())
          .set(BoardColumn(id: '', name: defaults[i], order: i).toMap());
    }
    return board;
  }

  Future<Board?> joinBoard(String code, String uid) async {
    final snap = await _boards.where('code', isEqualTo: code).limit(1).get();
    if (snap.docs.isEmpty) return null;
    final doc = snap.docs.first;
    await doc.reference.update({
      'memberUids': FieldValue.arrayUnion([uid])
    });
    final board = Board.fromMap(doc.id, doc.data());
    return board;
  }

  Stream<List<BoardColumn>> watchColumns(String boardId) => _boards
      .doc(boardId)
      .collection('columns')
      .orderBy('order')
      .snapshots()
      .map((snap) =>
          snap.docs.map((d) => BoardColumn.fromMap(d.id, d.data())).toList());

  Stream<List<BoardCard>> watchCards(String boardId) => _boards
      .doc(boardId)
      .collection('cards')
      .snapshots()
      .map((snap) =>
          snap.docs.map((d) => BoardCard.fromMap(d.id, d.data())).toList()
            ..sort((a, b) => a.order.compareTo(b.order)));

  Future<void> addCard(String boardId, BoardCard card) => _boards
      .doc(boardId)
      .collection('cards')
      .doc(card.id.isEmpty ? _uuid.v4() : card.id)
      .set(card.toMap());

  Future<void> moveCard(String boardId, BoardCard card, String toColumnId,
          int toOrder) =>
      _boards.doc(boardId).collection('cards').doc(card.id).update(
          card.copyWith(columnId: toColumnId, order: toOrder).toMap());

  Future<void> deleteCard(String boardId, String cardId) =>
      _boards.doc(boardId).collection('cards').doc(cardId).delete();

  String _inviteCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rnd = Random.secure();
    return List.generate(6, (_) => chars[rnd.nextInt(chars.length)]).join();
  }
}
