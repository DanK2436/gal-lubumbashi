import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_chrome.dart';
import 'theme.dart';

class DashboardSnapshot {
  const DashboardSnapshot({
    required this.videos,
    required this.formations,
    required this.machines,
    required this.posts,
    required this.subscribers,
    required this.contacts,
    required this.pendingReservations,
    required this.pendingRegistrations,
  });

  final int videos;
  final int formations;
  final int machines;
  final int posts;
  final int subscribers;
  final int contacts;
  final int pendingReservations;
  final int pendingRegistrations;
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.onOpen});

  final void Function(String label) onOpen;

  Future<DashboardSnapshot> _load() async {
    final client = Supabase.instance.client;
    Future<List<Map<String, dynamic>>> rows(String table, String orderBy) async {
      final data = await client.from(table).select().order(orderBy, ascending: false);
      return List<Map<String, dynamic>>.from(data);
    }

    final results = await Future.wait([
      rows('videos', 'created_at'),
      rows('formations', 'created_at'),
      rows('machines', 'created_at'),
      rows('blog_posts', 'created_at'),
      rows('newsletter_subscribers', 'subscribed_at'),
      rows('contact_messages', 'created_at'),
      rows('machine_reservations', 'created_at'),
      rows('formation_reservations', 'created_at'),
    ]);

    int pending(List<Map<String, dynamic>> list) => list.where((row) => isPendingStatus(row['status'])).length;

    return DashboardSnapshot(
      videos: results[0].length,
      formations: results[1].length,
      machines: results[2].length,
      posts: results[3].length,
      subscribers: results[4].length,
      contacts: results[5].length,
      pendingReservations: pending(results[6]),
      pendingRegistrations: pending(results[7]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DashboardSnapshot>(
      future: _load(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: GalColors.primary));
        }
        if (snapshot.hasError) {
          return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(snapshot.error.toString(), textAlign: TextAlign.center)));
        }
        final data = snapshot.data!;
        final today = formatGalDate(DateTime.now().toIso8601String());
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Expanded(child: PageIntro(title: 'Vue d\'ensemble', subtitle: 'Monitoring et statistiques de la plateforme GAL.')),
                Text(today, style: const TextStyle(fontWeight: FontWeight.w700, color: GalColors.primary)),
              ],
            ),
            LayoutBuilder(builder: (context, constraints) {
              final wide = constraints.maxWidth >= 800;
              final cards = [
                StatCard(icon: Icons.smart_display_outlined, value: '${data.videos}', label: 'Vidéos en ligne', note: 'Table videos', tint: GalColors.primaryLight, iconColor: GalColors.primary),
                StatCard(icon: Icons.school_outlined, value: '${data.formations}', label: 'Formations actives', note: 'Table formations', tint: GalColors.successBg, iconColor: GalColors.success),
                StatCard(icon: Icons.precision_manufacturing_outlined, value: '${data.machines}', label: 'Machines catalogue', note: 'Table machines', tint: GalColors.warningBg, iconColor: GalColors.warning),
                StatCard(icon: Icons.article_outlined, value: '${data.posts}', label: 'Articles publiés', note: 'Table blog_posts', tint: GalColors.infoBg, iconColor: GalColors.info),
              ];
              if (!wide) {
                return Column(children: [for (final card in cards) Padding(padding: const EdgeInsets.only(bottom: 12), child: card)]);
              }
              return Row(children: [for (final card in cards) Expanded(child: Padding(padding: const EdgeInsets.only(right: 12), child: card))]);
            }),
            const SizedBox(height: 8),
            LayoutBuilder(builder: (context, constraints) {
              final chart = AdminCard(
                title: 'Répartition du contenu',
                child: _Bars(values: [data.videos, data.formations, data.machines, data.posts], labels: const ['Vidéos', 'Formations', 'Machines', 'Articles']),
              );
              final side = Column(
                children: [
                  AdminCard(
                    title: 'À traiter',
                    child: data.pendingRegistrations == 0 && data.pendingReservations == 0
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(child: Text('Tout est à jour.', style: TextStyle(color: GalColors.muted))),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (data.pendingRegistrations > 0)
                                _Todo(count: data.pendingRegistrations, label: 'Inscription(s) en attente', onTap: () => onOpen('Inscriptions')),
                              if (data.pendingReservations > 0)
                                _Todo(count: data.pendingReservations, label: 'Réservation(s) machines', onTap: () => onOpen('Réservations')),
                            ],
                          ),
                  ),
                  AdminCard(
                    title: 'Actions rapides',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final label in ['Vidéos', 'Formations', 'Machines', 'Blog'])
                          FilledButton(onPressed: () => onOpen(label), child: Text(label)),
                      ],
                    ),
                  ),
                ],
              );
              if (constraints.maxWidth < 860) return Column(children: [chart, side]);
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: chart),
                  const SizedBox(width: 16),
                  Expanded(child: side),
                ],
              );
            }),
            LayoutBuilder(builder: (context, constraints) {
              final newsletter = AdminCard(
                title: 'Audience newsletter',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${data.subscribers}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    const Text('Abonnés enregistrés dans newsletter_subscribers.', style: TextStyle(color: GalColors.muted)),
                    const SizedBox(height: 12),
                    OutlinedButton(onPressed: () => onOpen('Newsletter'), child: const Text('Voir les abonnés')),
                  ],
                ),
              );
              final messages = AdminCard(
                title: 'Messages contact',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${data.contacts}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    const Text('Messages reçus dans contact_messages.', style: TextStyle(color: GalColors.muted)),
                    const SizedBox(height: 12),
                    OutlinedButton(onPressed: () => onOpen('Contacts'), child: const Text('Messagerie')),
                  ],
                ),
              );
              if (constraints.maxWidth < 700) return Column(children: [newsletter, messages]);
              return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: newsletter), const SizedBox(width: 16), Expanded(child: messages)]);
            }),
          ],
        );
      },
    );
  }
}

class _Todo extends StatelessWidget {
  const _Todo({required this.count, required this.label, required this.onTap});

  final int count;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: GalColors.warningBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFFDE68A))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$count $label', style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF92400E))),
          TextButton(onPressed: onTap, child: const Text('Gérer')),
        ],
      ),
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars({required this.values, required this.labels});

  final List<int> values;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final maxValue = values.fold<int>(1, (max, value) => value > max ? value : max);
    const colors = [GalColors.primary, GalColors.success, GalColors.warning, GalColors.info];
    return SizedBox(
      height: 220,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('${values[i]}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Container(
                      height: 150 * (values[i] / maxValue),
                      decoration: BoxDecoration(color: colors[i].withValues(alpha: 0.85), borderRadius: BorderRadius.circular(8)),
                    ),
                    const SizedBox(height: 8),
                    Text(labels[i], style: const TextStyle(fontSize: 12, color: GalColors.muted)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
