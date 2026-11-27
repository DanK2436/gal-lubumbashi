import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config.dart';
import 'theme.dart';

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
      backgroundColor: GalColors.bg,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: GalColors.border),
            ),
            child: ListView(
              shrinkWrap: true,
              children: [
                Center(child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset('assets/logo.jpg', width: 72, height: 72, fit: BoxFit.cover))),
                const SizedBox(height: 16),
                const Text('GAL Admin', textAlign: TextAlign.center, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: GalColors.text)),
                const SizedBox(height: 6),
                const Text('Groupement des Artisans de Lubumbashi', textAlign: TextAlign.center, style: TextStyle(color: GalColors.muted)),
                const SizedBox(height: 24),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'EMAIL'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'MOT DE PASSE'),
                  onSubmitted: (_) => _busy ? null : _submit(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: const TextStyle(color: GalColors.danger)),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: Text(_busy ? 'Connexion…' : 'Entrer'),
                  ),
                ),
                const SizedBox(height: 24),
                Text(galCopyright(), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: GalColors.muted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
