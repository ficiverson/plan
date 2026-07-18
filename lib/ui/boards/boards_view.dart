import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:plan_app/data/board_repository.dart';
import 'package:plan_app/models/board.dart';
import 'package:plan_app/services/auth_service.dart';
import 'package:plan_app/ui/board-detail/board_detail_view.dart';
import 'package:plan_app/ui/login/login_view.dart';

/// Lista de tableros del usuario, con crear/unirse por código (como Share).
class BoardsView extends StatelessWidget {
  const BoardsView({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.currentUser?.uid ?? '';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis tableros'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Salir',
            onPressed: () async {
              await AuthService.instance.signOut();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const LoginView()));
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Board>>(
        stream: BoardRepository.instance.watchBoards(uid),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final boards = snap.data!;
          if (boards.isEmpty) {
            return const Center(
                child: Text('Crea tu primer tablero con el botón +'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: boards.length,
            itemBuilder: (context, i) {
              final b = boards[i];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.view_kanban),
                  title: Text(b.name),
                  subtitle: Text('${b.memberUids.length} miembros · código ${b.code}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy, size: 18),
                    tooltip: 'Copiar código de invitación',
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: b.code));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Código copiado')));
                    },
                  ),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => BoardDetailView(board: b))),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateOrJoin(context, uid),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showCreateOrJoin(BuildContext context, String uid) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
            left: 20, right: 20, top: 20,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                  labelText: 'Nombre del tablero o código de invitación',
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final name = controller.text.trim();
                      if (name.isEmpty) return;
                      await BoardRepository.instance.createBoard(name, uid);
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                    },
                    child: const Text('Crear tablero'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final code = controller.text.trim().toUpperCase();
                      if (code.isEmpty) return;
                      final board =
                          await BoardRepository.instance.joinBoard(code, uid);
                      if (sheetContext.mounted) {
                        Navigator.pop(sheetContext);
                        if (board == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Código no válido')));
                        }
                      }
                    },
                    child: const Text('Unirme con código'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
