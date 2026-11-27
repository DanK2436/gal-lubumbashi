import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_chrome.dart';
import 'theme.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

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
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _load(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: GalColors.primary));
        }
        if (snapshot.hasError) {
          return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(snapshot.error.toString(), textAlign: TextAlign.center)));
        }
        final rows = snapshot.data ?? [];
        final byPage = <String, int>{};
        for (final row in rows) {
          final page = (row['page_title'] ?? row['page_url'] ?? 'Page inconnue').toString();
          byPage[page] = (byPage[page] ?? 0) + 1;
        }
        final ranked = byPage.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            PageIntro(title: 'Visites', subtitle: '${rows.length} dernières visites lues dans site_visits.'),
            AdminCard(
              title: 'Pages les plus vues',
              child: Column(
                children: [
                  for (final entry in ranked)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(child: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w600))),
                          Text('${entry.value}', style: const TextStyle(color: GalColors.primary, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  if (ranked.isEmpty) const Text('Aucune visite enregistrée.', style: TextStyle(color: GalColors.muted)),
                ],
              ),
            ),
            AdminCard(
              title: 'Journal',
              child: Column(
                children: [
                  for (final row in rows)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text((row['page_title'] ?? row['page_url'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('${formatGalDate(row['visited_at'])}  ·  ${(row['page_url'] ?? '').toString()}', style: const TextStyle(color: GalColors.muted)),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
