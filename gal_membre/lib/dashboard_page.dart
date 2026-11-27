import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data.dart';
import 'theme.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, required this.member, required this.onOpen});

  final MemberProfile member;
  final void Function(int index) onOpen;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<_Board> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_Board> _load() async {
    final repo = MemberRepository(Supabase.instance.client);
    final results = await Future.wait([
      repo.projects('chantier'),
      repo.projects('conception'),
      repo.announcements(),
    ]);
    bool active(Map<String, dynamic> row) => (row['status'] ?? 'active') == 'active';
    return _Board(
      chantiers: results[0].where(active).toList(),
      conceptions: results[1].where(active).toList(),
      annonces: results[2],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_Board>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: GalColors.primary));
        }
        if (snapshot.hasError) {
          return _Error(message: snapshot.error.toString(), onRetry: () => setState(() => _future = _load()));
        }
        final board = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Bienvenue, ${widget.member.firstName}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            const Text('Pilotez vos chantiers, suivez vos conceptions et restez informé des dernières annonces du Groupement.', style: TextStyle(color: GalColors.muted)),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _Stat('Chantiers actifs', board.chantiers.length, Icons.apartment_outlined, const Color(0xFFDBEAFE), const Color(0xFF1D4ED8), () => widget.onOpen(1)),
                _Stat('Conceptions', board.conceptions.length, Icons.architecture_outlined, const Color(0xFFFFEDD5), const Color(0xFFC2410C), () => widget.onOpen(2)),
                _Stat('Annonces', board.annonces.length, Icons.campaign_outlined, const Color(0xFFDCFCE7), const Color(0xFF047857), () => widget.onOpen(3)),
              ],
            ),
            const SizedBox(height: 20),
            _Recent(title: 'Chantiers récents', rows: board.chantiers.take(3).toList(), empty: 'Aucun chantier récent'),
            _Recent(title: 'Annonces récentes', rows: board.annonces.take(3).toList(), empty: 'Aucune annonce récente', titleKey: 'title', bodyKey: 'content', dateKey: 'sent_at'),
            _Recent(title: 'Conceptions récentes', rows: board.conceptions.take(3).toList(), empty: 'Aucune conception récente'),
          ],
        );
      },
    );
  }
}

class _Board {
  const _Board({required this.chantiers, required this.conceptions, required this.annonces});
  final List<Map<String, dynamic>> chantiers;
  final List<Map<String, dynamic>> conceptions;
  final List<Map<String, dynamic>> annonces;
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, this.icon, this.tint, this.color, this.onTap);
  final String label;
  final int value;
  final IconData icon;
  final Color tint;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: GalColors.border)),
            child: Row(
              children: [
                Container(width: 44, height: 44, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color)),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('$value', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                  Text(label, style: const TextStyle(color: GalColors.muted, fontSize: 13)),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Recent extends StatelessWidget {
  const _Recent({required this.title, required this.rows, required this.empty, this.titleKey = 'title', this.bodyKey = 'description', this.dateKey = 'created_at'});

  final String title;
  final List<Map<String, dynamic>> rows;
  final String empty;
  final String titleKey;
  final String bodyKey;
  final String dateKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: GalColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 12),
          if (rows.isEmpty) Text(empty, style: const TextStyle(color: GalColors.muted)),
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text((row[titleKey] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text((row[bodyKey] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: GalColors.muted)),
                  Text(formatGalDate(row[dateKey]), style: const TextStyle(fontSize: 12, color: GalColors.muted)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Error extends StatelessWidget {
  const _Error({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
        ]),
      ),
    );
  }
}
