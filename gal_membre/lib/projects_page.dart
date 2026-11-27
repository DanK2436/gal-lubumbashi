import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data.dart';
import 'theme.dart';

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key, required this.type, required this.title, required this.emptyTitle, required this.emptyText});

  final String type;
  final String title;
  final String emptyTitle;
  final String emptyText;

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = MemberRepository(Supabase.instance.client).projects(widget.type);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: GalColors.primary));
        }
        if (snapshot.hasError) return Center(child: Text(snapshot.error.toString()));
        final rows = (snapshot.data ?? []).where((row) => (row['status'] ?? 'active') == 'active').toList();
        if (rows.isEmpty) {
          return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(widget.emptyTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            const SizedBox(height: 6),
            Text(widget.emptyText, style: const TextStyle(color: GalColors.muted)),
          ]));
        }
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(widget.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            for (final row in rows) _ProjectCard(row: row),
          ],
        );
      },
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.row});
  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) {
    final image = (row['image'] ?? '').toString();
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: GalColors.border)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (image.isNotEmpty) Image.network(image, height: 180, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox(height: 12)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: GalColors.primaryLight, borderRadius: BorderRadius.circular(99)),
                  child: const Text('Actif', style: TextStyle(color: GalColors.primaryDark, fontWeight: FontWeight.w700, fontSize: 12)),
                ),
                const SizedBox(height: 8),
                Text((row['title'] ?? '').toString(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text((row['description'] ?? '').toString(), style: const TextStyle(color: GalColors.muted)),
                const SizedBox(height: 8),
                Text('Publié le ${formatGalDate(row['created_at'])}', style: const TextStyle(fontSize: 12, color: GalColors.muted)),
                if ((row['location'] ?? '').toString().isNotEmpty) Text((row['location']).toString(), style: const TextStyle(fontSize: 12, color: GalColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
