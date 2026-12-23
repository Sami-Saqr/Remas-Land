import 'dart:ui';

/// Shared parsing helpers for mapping Supabase rows into Drift companions.
abstract final class SupabaseParsing {
  static const String idPrefix = 'sb_';

  static String remoteId(String rawId) =>
      rawId.startsWith(idPrefix) ? rawId : '$idPrefix$rawId';

  static String? nullableRemoteId(dynamic rawId) {
    final value = rawId?.toString().trim() ?? '';
    return value.isEmpty ? null : remoteId(value);
  }

  static String textOr(dynamic primary, [dynamic fallback, String def = '']) {
    final p = primary?.toString().trim() ?? '';
    if (p.isNotEmpty) return p;
    final f = fallback?.toString().trim() ?? '';
    if (f.isNotEmpty) return f;
    return def;
  }

  static String? nullableText(dynamic value) {
    final s = value?.toString().trim() ?? '';
    return s.isEmpty ? null : s;
  }

  static int parseHexColor(dynamic raw, int fallbackHex) {
    if (raw is num) return raw.toInt();
    final str = raw?.toString().trim() ?? '';
    if (str.isEmpty) return fallbackHex;

    var normalized = str.toUpperCase();
    if (normalized.startsWith('#')) {
      normalized = normalized.substring(1);
    } else if (normalized.startsWith('0X')) {
      normalized = normalized.substring(2);
    }
    if (normalized.length == 6) {
      normalized = 'FF$normalized';
    }
    if (normalized.length != 8) return fallbackHex;
    return int.tryParse(normalized, radix: 16) ?? fallbackHex;
  }

  static int? parseNullableHexColor(dynamic raw) {
    if (raw == null) return null;
    if (raw is num) return raw.toInt();
    final str = raw.toString().trim();
    if (str.isEmpty) return null;
    final parsed = parseHexColor(str, -1);
    return parsed == -1 ? null : parsed;
  }

  static Color? colorFromHex(int? hex) => hex == null ? null : Color(hex);

  static DateTime? parseDateTime(dynamic raw) {
    if (raw == null) return null;
    if (raw is DateTime) return raw;
    return DateTime.tryParse(raw.toString());
  }

  static bool boolOr(dynamic raw, bool fallback) =>
      raw is bool ? raw : fallback;
}
