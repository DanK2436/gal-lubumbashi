import 'package:supabase_flutter/supabase_flutter.dart';

class MemberProfile {
  const MemberProfile({required this.id, required this.email, required this.name, required this.phone, required this.company, required this.specialty, required this.status});

  final String id;
  final String email;
  final String name;
  final String phone;
  final String company;
  final String specialty;
  final String status;

  String get firstName => name.split(' ').first;

  factory MemberProfile.fromRow(Map<String, dynamic> row) {
    return MemberProfile(
      id: row['id'].toString(),
      email: (row['email'] ?? '').toString(),
      name: (row['name'] ?? 'Artisan').toString(),
      phone: (row['phone'] ?? '').toString(),
      company: (row['company'] ?? '').toString(),
      specialty: (row['specialty'] ?? '').toString(),
      status: (row['status'] ?? '').toString(),
    );
  }
}

class MemberRepository {
  MemberRepository(this.client);

  final SupabaseClient client;

  Future<String> resolveEmail(String identifier) async {
    final clean = identifier.trim().toLowerCase();
    if (clean.contains('@')) return clean;
    final data = await client.rpc('resolve_member_email', params: {'identifier': clean});
    if (data == null || data.toString().isEmpty) {
      throw Exception('Identifiant non reconnu. Vérifiez votre email ou téléphone.');
    }
    return data.toString().toLowerCase();
  }

  Future<MemberProfile> signIn(String identifier, String password) async {
    final email = await resolveEmail(identifier);
    await client.auth.signInWithPassword(email: email, password: password);
    final profile = await loadProfile();
    if (profile == null || profile.status == 'suspended') {
      await client.auth.signOut();
      throw Exception('Ce compte n\'a pas accès à l\'espace membres.');
    }
    return profile;
  }

  Future<MemberProfile?> loadProfile() async {
    final email = client.auth.currentUser?.email;
    if (email == null) return null;
    final row = await client
        .from('members')
        .select('id, email, name, phone, company, specialty, status, auth_user_id')
        .ilike('email', email)
        .maybeSingle();
    if (row == null) return null;
    return MemberProfile.fromRow(row);
  }

  Future<List<Map<String, dynamic>>> projects(String type) async {
    final rows = await client.from('projects').select().eq('type', type).order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> announcements() async {
    final rows = await client.from('announcements').select().order('sent_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> messagesFor(String memberId) async {
    final personal = await client.from('messages').select().eq('recipient_id', memberId).order('sent_at', ascending: false);
    final global = await client.from('messages').select().eq('recipient_id', 'all').order('sent_at', ascending: false);
    final rows = [...List<Map<String, dynamic>>.from(personal), ...List<Map<String, dynamic>>.from(global)];
    rows.sort((a, b) => (b['sent_at'] ?? '').toString().compareTo((a['sent_at'] ?? '').toString()));
    return rows;
  }

  Future<void> markRead(String id) async {
    await client.from('messages').update({'read': true}).eq('id', id);
  }

  Future<void> addComment(Map<String, dynamic> message, MemberProfile member, String text) async {
    final comments = List<Map<String, dynamic>>.from((message['comments'] as List?) ?? []);
    comments.add({
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'memberId': member.id,
      'memberName': member.name,
      'text': text,
      'createdAt': DateTime.now().toIso8601String(),
    });
    await client.from('messages').update({'comments': comments}).eq('id', message['id']);
  }
}
