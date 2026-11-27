import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum FieldKind { text, long, number, choice, tags, specs, secret }

class FieldSpec {
  const FieldSpec(
    this.key,
    this.label, {
    this.kind = FieldKind.text,
    this.options = const [],
    this.required = false,
  });

  final String key;
  final String label;
  final FieldKind kind;
  final List<String> options;
  final bool required;
}

class ColumnSpec {
  const ColumnSpec(this.label, this.keys, {this.image = false, this.duration = false, this.date = false});

  final String label;
  final List<String> keys;
  final bool image;
  final bool duration;
  final bool date;
}

class SectionDef {
  const SectionDef({
    required this.label,
    required this.icon,
    required this.table,
    required this.fields,
    this.subtitle = '',
    this.columns = const [],
    this.orderBy = 'created_at',
    this.fixedColumn,
    this.fixedValue,
    this.canCreate = true,
    this.canEdit = true,
    this.canConfirm = false,
    this.titleKey,
  });

  final String label;
  final IconData icon;
  final String table;
  final List<FieldSpec> fields;
  final String subtitle;
  final List<ColumnSpec> columns;
  final String orderBy;
  final String? fixedColumn;
  final String? fixedValue;
  final bool canCreate;
  final bool canEdit;
  final bool canConfirm;
  final String? titleKey;

  String titleOf(Map<String, dynamic> row) {
    final key = titleKey ?? fields.first.key;
    return (row[key] ?? 'Sans titre').toString();
  }
}

String slugify(String input) {
  var value = input.toLowerCase();
  const replacements = {
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'à': 'a',
    'â': 'a',
    'ù': 'u',
    'û': 'u',
    'ô': 'o',
    'î': 'i',
    'ï': 'i',
    'ç': 'c',
  };
  replacements.forEach((from, to) => value = value.replaceAll(from, to));
  value = value.replaceAll(RegExp(r'[^a-z0-9]+'), '-');
  value = value.replaceAll(RegExp(r'^-+|-+$'), '');
  return value.isEmpty ? 'element' : value;
}

Future<void> saveMember(
  SupabaseClient client,
  Map<String, dynamic> values,
  String? id,
) async {
  final password = (values.remove('password') ?? '').toString();
  values.removeWhere((key, value) => value == null || value == '');
  if (values['email'] != null) {
    values['email'] = values['email'].toString().trim().toLowerCase();
  }

  if (id == null) {
    if (password.isNotEmpty) {
      final created = await client.rpc('create_user_command', params: {
        'email': values['email'],
        'password': password,
        'user_metadata': {
          'name': values['name'] ?? '',
          'phone': values['phone'] ?? '',
        },
      });
      if (created != null) values['auth_user_id'] = created.toString();
    }
    await client.from('members').insert(values);
    return;
  }

  if (password.isNotEmpty) {
    final existing = await client.from('members').select('email').eq('id', id).maybeSingle();
    final email = (existing?['email'] ?? values['email']).toString().toLowerCase();
    await client.rpc('update_user_password_command', params: {
      'target_email': email,
      'new_password': password,
    });
  }
  if (values.isNotEmpty) {
    await client.from('members').update(values).eq('id', id);
  }
}

const videoFields = [
  FieldSpec('title', 'Titre', required: true),
  FieldSpec('category', 'Catégorie', required: true),
  FieldSpec('url', 'URL de la vidéo', required: true),
  FieldSpec('thumbnail', 'Vignette', required: true),
  FieldSpec('durationSeconds', 'Durée (secondes)', kind: FieldKind.number),
  FieldSpec('description', 'Description', kind: FieldKind.long),
  FieldSpec('status', 'Statut', kind: FieldKind.choice, options: ['active', 'draft', 'archived']),
];

const formationFields = [
  FieldSpec('title', 'Titre', required: true),
  FieldSpec('description', 'Description', kind: FieldKind.long, required: true),
  FieldSpec('level', 'Niveau', kind: FieldKind.choice, options: ['Débutant', 'Intermédiaire', 'Avancé'], required: true),
  FieldSpec('duration', 'Durée', required: true),
  FieldSpec('price', 'Prix', required: true),
  FieldSpec('modules', 'Modules (un par ligne)', kind: FieldKind.tags, required: true),
  FieldSpec('category', 'Catégorie'),
  FieldSpec('image', 'Image'),
  FieldSpec('instructor', 'Formateur'),
  FieldSpec('status', 'Statut', kind: FieldKind.choice, options: ['active', 'draft', 'archived']),
];

const machineFields = [
  FieldSpec('name', 'Nom', required: true),
  FieldSpec('slug', 'Identifiant URL'),
  FieldSpec('category', 'Catégorie', kind: FieldKind.choice, options: ['Agroalimentaire', 'Construction', 'Sur Mesure'], required: true),
  FieldSpec('status', 'Statut', kind: FieldKind.choice, options: ['Disponible', 'Sur commande', 'Épuisé']),
  FieldSpec('description', 'Description', kind: FieldKind.long),
  FieldSpec('image', 'Image', required: true),
  FieldSpec('priceRange', 'Fourchette de prix'),
  FieldSpec('specs', 'Spécifications (Libellé | Valeur)', kind: FieldKind.specs),
  FieldSpec('defaultWhatsAppMessage', 'Message WhatsApp', kind: FieldKind.long),
];

const blogFields = [
  FieldSpec('title', 'Titre', required: true),
  FieldSpec('slug', 'Identifiant URL'),
  FieldSpec('excerpt', 'Extrait', kind: FieldKind.long, required: true),
  FieldSpec('content', 'Contenu', kind: FieldKind.long, required: true),
  FieldSpec('author', 'Auteur', required: true),
  FieldSpec('category', 'Catégorie', kind: FieldKind.choice, options: ['Tutoriels', 'Actualités', 'Conseils', 'Études de cas'], required: true),
  FieldSpec('tags', 'Mots-clés (un par ligne)', kind: FieldKind.tags),
  FieldSpec('image', 'Image', required: true),
  FieldSpec('status', 'Statut', kind: FieldKind.choice, options: ['draft', 'published', 'archived']),
];

const projectFields = [
  FieldSpec('title', 'Titre', required: true),
  FieldSpec('description', 'Description', kind: FieldKind.long),
  FieldSpec('image', 'Image'),
  FieldSpec('location', 'Lieu'),
  FieldSpec('client', 'Client'),
  FieldSpec('date_debut', 'Début (AAAA-MM-JJ)'),
  FieldSpec('date_fin', 'Fin (AAAA-MM-JJ)'),
  FieldSpec('status', 'Statut', kind: FieldKind.choice, options: ['active', 'completed', 'archived']),
];

const memberFields = [
  FieldSpec('name', 'Nom', required: true),
  FieldSpec('email', 'Email', required: true),
  FieldSpec('phone', 'Téléphone'),
  FieldSpec('company', 'Structure'),
  FieldSpec('specialty', 'Spécialité'),
  FieldSpec('status', 'Statut', kind: FieldKind.choice, options: ['active', 'inactive', 'suspended']),
  FieldSpec('password', 'Mot de passe de connexion', kind: FieldKind.secret),
];

const messageFields = [
  FieldSpec('subject', 'Sujet', required: true),
  FieldSpec('recipient_id', 'Destinataire (id membre ou all)', required: true),
  FieldSpec('sender', 'Expéditeur'),
  FieldSpec('content', 'Message', kind: FieldKind.long, required: true),
];

const announcementFields = [
  FieldSpec('title', 'Titre', required: true),
  FieldSpec('content', 'Contenu', kind: FieldKind.long, required: true),
  FieldSpec('sender', 'Expéditeur'),
  FieldSpec('priority', 'Priorité', kind: FieldKind.choice, options: ['low', 'normal', 'high', 'urgent']),
];

const statusFields = [
  FieldSpec('status', 'Statut', kind: FieldKind.choice, options: ['pending', 'confirmed', 'cancelled', 'completed', 'En attente', 'Confirmé']),
];

const contactFields = [
  FieldSpec('status', 'Statut', kind: FieldKind.choice, options: ['new', 'read', 'replied', 'archived']),
];
