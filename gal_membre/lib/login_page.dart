import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data.dart';
import 'theme.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await MemberRepository(Supabase.instance.client).signIn(_identifier.text, _password.text);
    } catch (error) {
      final message = error.toString();
      setState(() {
        _error = message.contains('Invalid login credentials')
            ? 'Mot de passe incorrect pour cet utilisateur.'
            : 'Connexion impossible. Vérifiez votre email, téléphone et mot de passe.';
      });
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
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: GalColors.border)),
            child: ListView(
              shrinkWrap: true,
              children: [
                Center(child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset('assets/logo.jpg', width: 72, height: 72, fit: BoxFit.cover))),
                const SizedBox(height: 16),
                const Text('ESPACE MEMBRES', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 0.4)),
                const SizedBox(height: 6),
                const Text('Groupement des Artisans de Lubumbashi', textAlign: TextAlign.center, style: TextStyle(color: GalColors.muted)),
                const SizedBox(height: 24),
                TextField(controller: _identifier, decoration: const InputDecoration(labelText: 'EMAIL OU TÉLÉPHONE')),
                const SizedBox(height: 12),
                TextField(
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'MOT DE PASSE'),
                  onSubmitted: (_) => _busy ? null : _submit(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: const TextStyle(color: GalColors.primary)),
                ],
                const SizedBox(height: 16),
                SizedBox(width: double.infinity, height: 48, child: FilledButton(onPressed: _busy ? null : _submit, child: Text(_busy ? 'Connexion…' : 'Entrer'))),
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
