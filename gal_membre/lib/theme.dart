import 'package:flutter/material.dart';

class GalColors {
  static const primary = Color(0xFFDC2626);
  static const primaryDark = Color(0xFFB91C1C);
  static const primaryLight = Color(0xFFFEF2F2);
  static const bg = Color(0xFFF8FAFC);
  static const card = Color(0xFFFFFFFF);
  static const text = Color(0xFF0F172A);
  static const muted = Color(0xFF64748B);
  static const border = Color(0xFFE2E8F0);
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
}

ThemeData memberTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: GalColors.bg,
    colorScheme: const ColorScheme.light(
      primary: GalColors.primary,
      onPrimary: Colors.white,
      surface: GalColors.card,
      onSurface: GalColors.text,
      error: GalColors.primary,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: GalColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: GalColors.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: GalColors.primary, width: 1.5)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

String galCopyright() {
  const founded = 2025;
  final year = DateTime.now().year;
  final range = year > founded ? '$founded-$year' : '$founded';
  return '© $range GAL - Groupement des Artisans de Lubumbashi. Tous droits réservés.';
}

String formatGalDate(dynamic raw) {
  if (raw == null || raw.toString().isEmpty) return '—';
  final parsed = DateTime.tryParse(raw.toString());
  if (parsed == null) return raw.toString();
  const months = ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'];
  return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
}
