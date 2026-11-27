import 'package:flutter/material.dart';

/// Couleurs de css/admin.css (panneau web GAL).
class GalColors {
  static const primary = Color(0xFFDC2626);
  static const primaryDark = Color(0xFFB91C1C);
  static const primaryLight = Color(0xFFFEE2E2);
  static const secondary = Color(0xFF475569);
  static const bg = Color(0xFFF8FAFC);
  static const card = Color(0xFFFFFFFF);
  static const border = Color(0xFFE2E8F0);
  static const text = Color(0xFF0F172A);
  static const muted = Color(0xFF64748B);
  static const success = Color(0xFF10B981);
  static const successBg = Color(0xFFDCFCE7);
  static const warning = Color(0xFFF59E0B);
  static const warningBg = Color(0xFFFEF3C7);
  static const info = Color(0xFF3B82F6);
  static const infoBg = Color(0xFFDBEAFE);
  static const danger = Color(0xFFEF4444);
}

ThemeData galTheme() {
  const scheme = ColorScheme.light(
    primary: GalColors.primary,
    onPrimary: Colors.white,
    secondary: GalColors.secondary,
    onSecondary: Colors.white,
    surface: GalColors.card,
    onSurface: GalColors.text,
    error: GalColors.danger,
    onError: Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: GalColors.bg,
    dividerColor: GalColors.border,
    appBarTheme: const AppBarTheme(
      backgroundColor: GalColors.card,
      foregroundColor: GalColors.text,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: GalColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      labelStyle: const TextStyle(color: GalColors.muted, fontWeight: FontWeight.w600, fontSize: 13),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: GalColors.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: GalColors.primary, width: 1.5)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

String galCopyright() {
  const founded = 2025;
  final year = DateTime.now().year;
  final range = year > founded ? '$founded-$year' : '$founded';
  return '© $range GAL - Groupement des Artisans de Lubumbashi. Tous droits réservés.';
}

bool isPendingStatus(dynamic status) {
  final value = (status ?? '').toString().toLowerCase();
  return value == 'pending' || value == 'en attente' || value == 'new';
}

String statusLabel(dynamic status) {
  switch ((status ?? '').toString()) {
    case 'pending':
    case 'En attente':
      return 'En attente';
    case 'confirmed':
    case 'Confirmé':
      return 'Confirmé';
    case 'cancelled':
      return 'Annulé';
    case 'completed':
      return 'Terminé';
    case 'active':
      return 'Actif';
    case 'draft':
      return 'Brouillon';
    case 'archived':
      return 'Archivé';
    case 'published':
      return 'Publié';
    case 'inactive':
      return 'Inactif';
    case 'suspended':
      return 'Suspendu';
    case 'new':
      return 'Nouveau';
    case 'read':
      return 'Lu';
    case 'replied':
      return 'Répondu';
    case '':
      return '—';
    default:
      return status.toString();
  }
}

String formatGalDate(dynamic raw) {
  if (raw == null || raw.toString().isEmpty) return '—';
  final parsed = DateTime.tryParse(raw.toString());
  if (parsed == null) return raw.toString();
  const months = ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'];
  return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
}

String formatDuration(dynamic raw) {
  final seconds = int.tryParse(raw?.toString() ?? '') ?? 0;
  final minutes = seconds ~/ 60;
  final rest = seconds % 60;
  return '$minutes:${rest.toString().padLeft(2, '0')}';
}
