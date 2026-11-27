import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key, this.leading});

  final Widget? leading;

  Future<List<Map<String, dynamic>>> _load() async {
    final rows = await Supabase.instance.client
        .from('site_visits')
        .select('page_url, page_title, visited_at, referrer')
        .order('visited_at', ascending: false)
        .limit(100);
    return List<Map<String, dynamic>>.from(rows);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Visites'), leading: leading),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _load(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(snapshot.error.toString())));
          }
          final rows = snapshot.data ?? [];
          final byPage = <String, int>{};
          for (final row in rows) {
            final page = (row['page_url'] ?? 'inconnue').toString();
            byPage[page] = (byPage[page] ?? 0) + 1;
          }
          final ranked = byPage.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('${rows.length} visites récentes', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              for (final entry in ranked)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(entry.key),
                  trailing: Text(entry.value.toString()),
                ),
              const Divider(),
              for (final row in rows)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text((row['page_title'] ?? row['page_url'] ?? '').toString()),
                  subtitle: Text((row['visited_at'] ?? '').toString()),
                ),
            ],
          );
        },
      ),
    );
  }
}
