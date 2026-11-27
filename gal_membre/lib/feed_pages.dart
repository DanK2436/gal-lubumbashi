import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data.dart';
import 'theme.dart';

class AnnouncementsPage extends StatefulWidget {
  const AnnouncementsPage({super.key});

  @override
  State<AnnouncementsPage> createState() => _AnnouncementsPageState();
}

class _AnnouncementsPageState extends State<AnnouncementsPage> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = MemberRepository(Supabase.instance.client).announcements();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator(color: GalColors.primary));
        if (snapshot.hasError) return Center(child: Text(snapshot.error.toString()));
        final rows = snapshot.data ?? [];
        if (rows.isEmpty) {
          return const Center(child: Text('Les annonces de l\'administration apparaîtront ici.', style: TextStyle(color: GalColors.muted)));
        }
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Annonces', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            for (final row in rows)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: GalColors.border)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(formatGalDate(row['sent_at']), style: const TextStyle(color: GalColors.muted, fontSize: 12)),
                    const SizedBox(height: 6),
                    Text((row['title'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 6),
                    Text((row['content'] ?? '').toString()),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key, required this.member});

  final MemberProfile member;

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = MemberRepository(Supabase.instance.client).messagesFor(widget.member.id);
  }

  Future<void> _read(Map<String, dynamic> row) async {
    if (row['read'] == true) return;
    await MemberRepository(Supabase.instance.client).markRead(row['id'].toString());
    setState(_reload);
  }

  Future<void> _comment(Map<String, dynamic> row, String text) async {
    await MemberRepository(Supabase.instance.client).addComment(row, widget.member, text);
    setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator(color: GalColors.primary));
        if (snapshot.hasError) return Center(child: Text(snapshot.error.toString()));
        final rows = snapshot.data ?? [];
        if (rows.isEmpty) {
          return const Center(child: Text('Les messages de l\'administration apparaîtront ici.', style: TextStyle(color: GalColors.muted)));
        }
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Messages', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            for (final row in rows) _MessageCard(row: row, onRead: () => _read(row), onComment: (text) => _comment(row, text)),
          ],
        );
      },
    );
  }
}

class _MessageCard extends StatefulWidget {
  const _MessageCard({required this.row, required this.onRead, required this.onComment});

  final Map<String, dynamic> row;
  final VoidCallback onRead;
  final Future<void> Function(String text) onComment;

  @override
  State<_MessageCard> createState() => _MessageCardState();
}

class _MessageCardState extends State<_MessageCard> {
  final _comment = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unread = widget.row['read'] != true;
    final comments = List<Map<String, dynamic>>.from((widget.row['comments'] as List?) ?? []);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: unread ? GalColors.primaryLight : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: unread ? GalColors.primary : GalColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(formatGalDate(widget.row['sent_at']), style: const TextStyle(color: GalColors.muted, fontSize: 12)),
            if (unread) ...[
              const SizedBox(width: 8),
              const Text('Non lu', style: TextStyle(color: GalColors.primary, fontWeight: FontWeight.w700, fontSize: 12)),
            ],
          ]),
          const SizedBox(height: 6),
          Text((widget.row['subject'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 6),
          Text((widget.row['content'] ?? '').toString()),
          if (unread)
            Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: widget.onRead, child: const Text('Marquer comme lu'))),
          const Divider(),
          Text('Commentaires (${comments.length})', style: const TextStyle(fontWeight: FontWeight.w700)),
          for (final comment in comments)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('${comment['memberName'] ?? 'Membre'} · ${(comment['text'] ?? '')}'),
            ),
          const SizedBox(height: 8),
          TextField(controller: _comment, minLines: 1, maxLines: 3, decoration: const InputDecoration(hintText: 'Ajoutez un commentaire...')),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _sending
                ? null
                : () async {
                    final text = _comment.text.trim();
                    if (text.isEmpty) return;
                    setState(() => _sending = true);
                    await widget.onComment(text);
                    _comment.clear();
                    if (mounted) setState(() => _sending = false);
                  },
            child: const Text('Publier'),
          ),
        ],
      ),
    );
  }
}
