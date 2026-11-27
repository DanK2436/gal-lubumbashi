import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final client = Supabase.instance.client;
      final response = await client.auth.signInWithPassword(
        email: _email.text.trim().toLowerCase(),
        password: _password.text,
      );
      final email = response.user?.email ?? '';
      final admin = await client.from('admins').select('role, is_active').ilike('email', email).maybeSingle();
      final allowed = (admin != null && admin['is_active'] == true) || email == GalConfig.adminEmail;
      if (!allowed) {
        await client.auth.signOut();
        throw Exception('Ce compte n\'a pas accès à l\'administration.');
      }
    } catch (error) {
      setState(() => _error = 'Connexion impossible. Vérifiez l\'email et le mot de passe.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              Center(child: Image.asset('assets/logo.jpg', width: 96, height: 96, fit: BoxFit.cover)),
              const SizedBox(height: 16),
              Text('GAL Admin', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              const Text(
                'Groupement des Artisans de Lubumbashi',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Mot de passe', border: OutlineInputBorder()),
                onSubmitted: (_) => _busy ? null : _submit(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: Text(_busy ? 'Connexion…' : 'Entrer'),
              ),
              const SizedBox(height: 24),
              Text(
                _copyright(),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _copyright() {
  const founded = 2025;
  final year = DateTime.now().year;
  final range = year > founded ? '$founded-$year' : '$founded';
  return '© $range GAL - Groupement des Artisans de Lubumbashi. Tous droits réservés.';
}
