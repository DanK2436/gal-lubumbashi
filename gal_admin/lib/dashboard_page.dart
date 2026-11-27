import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, this.leading});

  final Widget? leading;

  static const _tables = {
    'Vidéos': 'videos',
    'Formations': 'formations',
    'Machines': 'machines',
    'Articles': 'blog_posts',
    'Membres': 'members',
    'Chantiers et conceptions': 'projects',
    'Messages': 'messages',
    'Annonces': 'announcements',
    'Contacts': 'contact_messages',
    'Newsletter': 'newsletter_subscribers',
    'Réservations': 'machine_reservations',
    'Inscriptions': 'formation_reservations',
  };

  Future<Map<String, int>> _counts() async {
    final client = Supabase.instance.client;
    final result = <String, int>{};
    for (final entry in _tables.entries) {
      final rows = await client.from(entry.value).select('id');
      result[entry.key] = (rows as List).length;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tableau de bord'), leading: leading),
      body: FutureBuilder<Map<String, int>>(
        future: _counts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(snapshot.error.toString())));
          }
          final counts = snapshot.data ?? {};
          return GridView.count(
            padding: const EdgeInsets.all(16),
            crossAxisCount: MediaQuery.sizeOf(context).width >= 900 ? 4 : 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              for (final entry in counts.entries)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(entry.value.toString(), style: Theme.of(context).textTheme.headlineMedium),
                        const SizedBox(height: 4),
                        Text(entry.key),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
