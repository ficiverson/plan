import 'package:flutter/material.dart';
import 'package:plan_app/services/auth_service.dart';
import 'package:plan_app/ui/boards/boards_view.dart';
import 'package:plan_app/utils/plan_colors.dart';

/// Login con email/contraseña. Mismo patrón visual que Share.
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _registering = false;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    AuthService.instance.authState.listen((user) {
      if (user != null && mounted) {
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const BoardsView()));
      }
    });
  }

  Future<void> _submit() async {
    setState(() { _loading = true; _error = null; });
    try {
      if (_registering) {
        await AuthService.instance
            .register(_email.text.trim(), _password.text, _name.text.trim());
      } else {
        await AuthService.instance.signIn(_email.text.trim(), _password.text);
      }
    } catch (e) {
      setState(() => _error = 'No se pudo iniciar sesión: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.view_kanban, size: 64, color: PlanColors.primary),
                const SizedBox(height: 12),
                Text('Plan',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium),
                Text('Tableros kanban para tu equipo',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 24),
                if (_registering)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextField(
                      controller: _name,
                      decoration: const InputDecoration(
                          labelText: 'Nombre', border: OutlineInputBorder()),
                    ),
                  ),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                      labelText: 'Email', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(
                      labelText: 'Contraseña', border: OutlineInputBorder()),
                  onSubmitted: (_) => _submit(),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(_error!,
                        style: const TextStyle(color: PlanColors.error)),
                  ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          height: 18, width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(_registering ? 'Crear cuenta' : 'Entrar'),
                ),
                TextButton(
                  onPressed: () => setState(() => _registering = !_registering),
                  child: Text(_registering
                      ? 'Ya tengo cuenta'
                      : 'Crear una cuenta nueva'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
