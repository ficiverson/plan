import 'package:flutter/material.dart';
import 'package:plan_app/data/board_repository.dart';
import 'package:plan_app/models/board.dart';
import 'package:plan_app/models/board_card.dart';
import 'package:plan_app/models/board_column.dart';
import 'package:plan_app/services/auth_service.dart';
import 'package:plan_app/utils/plan_colors.dart';
import 'package:uuid/uuid.dart';

/// Vista kanban: columnas en scroll horizontal, tarjetas arrastrables.
class BoardDetailView extends StatelessWidget {
  final Board board;
  const BoardDetailView({super.key, required this.board});

  @override
  Widget build(BuildContext context) {
    final repo = BoardRepository.instance;
    return Scaffold(
      appBar: AppBar(title: Text(board.name)),
      body: StreamBuilder<List<BoardColumn>>(
        stream: repo.watchColumns(board.id),
        builder: (context, colSnap) {
          if (!colSnap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final columns = colSnap.data!;
          return StreamBuilder<List<BoardCard>>(
            stream: repo.watchCards(board.id),
            builder: (context, cardSnap) {
              final cards = cardSnap.data ?? const <BoardCard>[];
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(12),
                children: [
                  for (final col in columns)
                    _ColumnWidget(
                      board: board,
                      column: col,
                      cards: cards
                          .where((c) => c.columnId == col.id)
                          .toList(),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _ColumnWidget extends StatelessWidget {
  final Board board;
  final BoardColumn column;
  final List<BoardCard> cards;
  const _ColumnWidget(
      {required this.board, required this.column, required this.cards});

  @override
  Widget build(BuildContext context) {
    final repo = BoardRepository.instance;
    return DragTarget<BoardCard>(
      onAcceptWithDetails: (details) => repo.moveCard(
          board.id, details.data, column.id, cards.length),
      builder: (context, candidates, rejected) => Container(
        width: 280,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest
              .withValues(alpha: candidates.isEmpty ? 0.5 : 0.8),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text('${column.name} (${cards.length})',
                        style: Theme.of(context).textTheme.titleSmall),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add, size: 18),
                    tooltip: 'Añadir tarjeta',
                    onPressed: () => _addCard(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final card in cards)
                    LongPressDraggable<BoardCard>(
                      data: card,
                      feedback: Material(
                        color: Colors.transparent,
                        child: SizedBox(width: 260, child: _CardTile(card: card)),
                      ),
                      childWhenDragging: Opacity(
                          opacity: 0.4, child: _CardTile(card: card)),
                      child: _CardTile(
                        card: card,
                        onDelete: () =>
                            repo.deleteCard(board.id, card.id),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addCard(BuildContext context) {
    final title = TextEditingController();
    final desc = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Nueva tarjeta en ${column.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: title,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Título')),
            TextField(
                controller: desc,
                decoration: const InputDecoration(labelText: 'Descripción')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              if (title.text.trim().isEmpty) return;
              BoardRepository.instance.addCard(
                board.id,
                BoardCard(
                  id: const Uuid().v4(),
                  title: title.text.trim(),
                  description: desc.text.trim(),
                  columnId: column.id,
                  order: cards.length,
                  labelColorIndex:
                      title.text.length % PlanColors.cardLabels.length,
                  createdBy: AuthService.instance.currentUser?.uid ?? '',
                  createdAt: DateTime.now(),
                ),
              );
              Navigator.pop(dialogContext);
            },
            child: const Text('Añadir'),
          ),
        ],
      ),
    );
  }
}

class _CardTile extends StatelessWidget {
  final BoardCard card;
  final VoidCallback? onDelete;
  const _CardTile({required this.card, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 36,
              decoration: BoxDecoration(
                color: PlanColors
                    .cardLabels[card.labelColorIndex % PlanColors.cardLabels.length],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(card.title,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  if (card.description.isNotEmpty)
                    Text(card.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.close, size: 16),
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }
}
