import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_chrome.dart';
import 'models.dart';
import 'theme.dart';

class ResourcePage extends StatefulWidget {
  const ResourcePage({super.key, required this.section, this.customSave});

  final SectionDef section;
  final Future<void> Function(Map<String, dynamic> values, String? id)? customSave;

  @override
  State<ResourcePage> createState() => _ResourcePageState();
}

class _ResourcePageState extends State<ResourcePage> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    var query = Supabase.instance.client.from(widget.section.table).select();
    final column = widget.section.fixedColumn;
    final value = widget.section.fixedValue;
    if (column != null && value != null) {
      query = query.eq(column, value);
    }
    final rows = await query.order(widget.section.orderBy, ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _edit([Map<String, dynamic>? row]) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => _EditorDialog(
        section: widget.section,
        row: row,
        customSave: widget.customSave,
      ),
    );
    if (saved == true) _reload();
  }

  Future<void> _confirm(Map<String, dynamic> row) async {
    final current = (row['status'] ?? '').toString();
    final next = current == 'En attente' || current == 'Confirmé' ? 'Confirmé' : 'confirmed';
    await Supabase.instance.client.from(widget.section.table).update({'status': next}).eq('id', row['id']);
    _reload();
  }

  Future<void> _delete(Map<String, dynamic> row) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer'),
        content: Text('Supprimer « ${widget.section.titleOf(row)} » ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirmed != true) return;
    await Supabase.instance.client.from(widget.section.table).delete().eq('id', row['id']);
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final section = widget.section;
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: GalColors.primary));
        }
        if (snapshot.hasError) {
          return _ErrorPane(message: snapshot.error.toString(), onRetry: _reload);
        }
        final rows = snapshot.data ?? [];
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            PageIntro(title: section.label, subtitle: section.subtitle),
            AdminCard(
              title: '${section.label} (${rows.length})',
              trailing: Wrap(
                spacing: 8,
                children: [
                  IconButton(tooltip: 'Actualiser', onPressed: _reload, icon: const Icon(Icons.refresh, color: GalColors.muted)),
                  if (section.canCreate)
                    FilledButton.icon(onPressed: () => _edit(), icon: const Icon(Icons.add, size: 18), label: const Text('Ajouter')),
                ],
              ),
              child: DataTableCard(
                columns: section.columns,
                rows: rows,
                canEdit: section.canEdit,
                onEdit: _edit,
                onDelete: _delete,
                onConfirm: section.canConfirm ? _confirm : null,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EditorDialog extends StatefulWidget {
  const _EditorDialog({required this.section, this.row, this.customSave});

  final SectionDef section;
  final Map<String, dynamic>? row;
  final Future<void> Function(Map<String, dynamic> values, String? id)? customSave;

  @override
  State<_EditorDialog> createState() => _EditorDialogState();
}

class _EditorDialogState extends State<_EditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final field in widget.section.fields)
        field.key: TextEditingController(text: _initial(field)),
    };
  }

  String _initial(FieldSpec field) {
    final raw = widget.row?[field.key];
    if (field.kind == FieldKind.secret || raw == null) return '';
    if (field.kind == FieldKind.tags && raw is List) return raw.join('\n');
    if (field.kind == FieldKind.specs && raw is List) {
      return raw.map((item) {
        if (item is Map) return '${item['label'] ?? ''} | ${item['value'] ?? ''}';
        return item.toString();
      }).join('\n');
    }
    return raw.toString();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Map<String, dynamic> _values() {
    final values = <String, dynamic>{};
    for (final field in widget.section.fields) {
      final text = _controllers[field.key]!.text.trim();
      if (field.kind == FieldKind.secret) {
        if (text.isNotEmpty) values[field.key] = text;
        continue;
      }
      if (text.isEmpty) continue;
      switch (field.kind) {
        case FieldKind.number:
          values[field.key] = int.tryParse(text) ?? 0;
        case FieldKind.tags:
          values[field.key] = text.split(RegExp(r'[\n,]')).map((item) => item.trim()).where((item) => item.isNotEmpty).toList();
        case FieldKind.specs:
          values[field.key] = text.split('\n').where((line) => line.trim().isNotEmpty).map((line) {
            final parts = line.split('|');
            return {
              'label': parts.first.trim(),
              'value': parts.length > 1 ? parts.sublist(1).join('|').trim() : '',
            };
          }).toList();
        default:
          values[field.key] = text;
      }
    }
    if (values.containsKey('slug') && (values['slug'] ?? '').toString().isEmpty) {
      values.remove('slug');
    }
    if (widget.section.fields.any((field) => field.key == 'slug') && !values.containsKey('slug')) {
      final source = (values['name'] ?? values['title'] ?? '').toString();
      if (source.isNotEmpty) values['slug'] = slugify(source);
    }
    final column = widget.section.fixedColumn;
    final fixed = widget.section.fixedValue;
    if (column != null && fixed != null) values[column] = fixed;
    return values;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final values = _values();
      final id = widget.row?['id']?.toString();
      if (widget.customSave != null) {
        await widget.customSave!(values, id);
      } else if (id == null) {
        await Supabase.instance.client.from(widget.section.table).insert(values);
      } else {
        await Supabase.instance.client.from(widget.section.table).update(values).eq('id', id);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.row != null;
    return AlertDialog(
      title: Text(editing ? 'Modifier' : 'Ajouter'),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final field in widget.section.fields) _field(field),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context, false), child: const Text('Annuler')),
        FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Enregistrement…' : 'Enregistrer')),
      ],
    );
  }

  Widget _field(FieldSpec field) {
    if (field.kind == FieldKind.choice) {
      final current = _controllers[field.key]!.text;
      final value = field.options.contains(current) ? current : null;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: DropdownButtonFormField<String>(
          initialValue: value,
          decoration: InputDecoration(labelText: field.label, border: const OutlineInputBorder()),
          items: [
            for (final option in field.options) DropdownMenuItem(value: option, child: Text(option)),
          ],
          onChanged: (selected) => _controllers[field.key]!.text = selected ?? '',
          validator: field.required ? (selected) => (selected == null || selected.isEmpty) ? 'Champ requis' : null : null,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: _controllers[field.key],
        obscureText: field.kind == FieldKind.secret,
        minLines: field.kind == FieldKind.long || field.kind == FieldKind.tags || field.kind == FieldKind.specs ? 3 : 1,
        maxLines: field.kind == FieldKind.secret ? 1 : 8,
        decoration: InputDecoration(
          labelText: field.label,
          border: const OutlineInputBorder(),
          helperText: field.kind == FieldKind.secret ? 'Laissé vide, le mot de passe actuel est conservé.' : null,
        ),
        validator: (value) {
          if (!field.required) return null;
          if (field.kind == FieldKind.secret && widget.row != null) return null;
          if (value == null || value.trim().isEmpty) return 'Champ requis';
          return null;
        },
      ),
    );
  }
}

class _ErrorPane extends StatelessWidget {
  const _ErrorPane({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 40),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
          ],
        ),
      ),
    );
  }
}
