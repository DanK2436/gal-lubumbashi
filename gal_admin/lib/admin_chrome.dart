import 'package:flutter/material.dart';

import 'models.dart';
import 'theme.dart';

class PageIntro extends StatelessWidget {
  const PageIntro({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: GalColors.text, letterSpacing: -0.4)),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: GalColors.muted, fontSize: 15)),
          ],
        ],
      ),
    );
  }
}

class AdminCard extends StatelessWidget {
  const AdminCard({super.key, required this.child, this.title, this.trailing});

  final Widget child;
  final String? title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: GalColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GalColors.border),
        boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              children: [
                Expanded(child: Text(title!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: GalColors.text))),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 20),
          ],
          child,
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.icon, required this.value, required this.label, required this.note, required this.tint, required this.iconColor});

  final IconData icon;
  final String value;
  final String label;
  final String note;
  final Color tint;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GalColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GalColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: GalColors.text, height: 1.1)),
                const SizedBox(height: 4),
                Text(label.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: GalColors.muted, letterSpacing: 0.3)),
                const SizedBox(height: 6),
                Text(note, style: const TextStyle(fontSize: 12, color: GalColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    final label = statusLabel(value);
    Color bg = GalColors.primaryLight;
    Color fg = GalColors.primaryDark;
    if (label == 'Confirmé' || label == 'Actif' || label == 'Publié' || label == 'Disponible') {
      bg = GalColors.successBg;
      fg = const Color(0xFF047857);
    } else if (label == 'En attente' || label == 'Brouillon' || label == 'Nouveau' || label == 'Sur commande') {
      bg = GalColors.warningBg;
      fg = const Color(0xFFB45309);
    } else if (label == 'Annulé' || label == 'Épuisé' || label == 'Suspendu') {
      bg = const Color(0xFFFEE2E2);
      fg = GalColors.primaryDark;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class DataTableCard extends StatelessWidget {
  const DataTableCard({
    super.key,
    required this.columns,
    required this.rows,
    required this.onEdit,
    required this.onDelete,
    this.onConfirm,
    this.canEdit = true,
  });

  final List<ColumnSpec> columns;
  final List<Map<String, dynamic>> rows;
  final void Function(Map<String, dynamic> row) onEdit;
  final void Function(Map<String, dynamic> row) onDelete;
  final void Function(Map<String, dynamic> row)? onConfirm;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(child: Text('Aucun élément pour le moment.', style: TextStyle(color: GalColors.muted))),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: MediaQuery.sizeOf(context).width - 80),
        child: DataTable(
          headingRowColor: const WidgetStatePropertyAll(GalColors.bg),
          headingTextStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: GalColors.muted, letterSpacing: 0.6),
          dataTextStyle: const TextStyle(fontSize: 14, color: GalColors.text),
          columns: [
            for (final column in columns) DataColumn(label: Text(column.label.toUpperCase())),
            const DataColumn(label: Text('ACTIONS')),
          ],
          rows: [
            for (final row in rows)
              DataRow(cells: [
                for (final column in columns) DataCell(_cell(column, row)),
                DataCell(Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onConfirm != null && isPendingStatus(row['status']))
                      TextButton(onPressed: () => onConfirm!(row), child: const Text('Confirmer')),
                    if (canEdit) IconButton(tooltip: 'Modifier', onPressed: () => onEdit(row), icon: const Icon(Icons.edit_outlined, size: 18)),
                    IconButton(tooltip: 'Supprimer', onPressed: () => onDelete(row), icon: const Icon(Icons.delete_outline, size: 18, color: GalColors.danger)),
                  ],
                )),
              ]),
          ],
        ),
      ),
    );
  }

  Widget _cell(ColumnSpec column, Map<String, dynamic> row) {
    dynamic raw;
    for (final key in column.keys) {
      final value = row[key];
      if (value != null && value.toString().isNotEmpty) {
        raw = value;
        break;
      }
    }
    if (column.image) {
      final url = raw?.toString() ?? '';
      if (url.isEmpty) return const Text('—');
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(url, width: 56, height: 36, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported_outlined, size: 18)),
      );
    }
    if (raw is bool) return StatusBadge(value: raw ? 'active' : 'inactive');
    if (column.duration) return Text(formatDuration(raw));
    if (column.date) return Text(formatGalDate(raw), style: const TextStyle(color: GalColors.muted));
    final text = raw?.toString() ?? '—';
    if (column.keys.contains('status') || column.keys.contains('priority')) return StatusBadge(value: text == '—' ? '' : text);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}
