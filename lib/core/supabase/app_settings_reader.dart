import 'dart:convert';
import 'dart:developer' as developer;

import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/database/daos/catalog_dao.dart';

/// Reads whitelisted display-only settings from local `app_settings` cache,
/// falling back to compiled local defaults whenever a key is missing or null.
///
/// NOTE: Fee values read here are for DISPLAY ONLY; real order totals must be
/// computed on the server at checkout.
abstract final class AppSettingsReader {
  static Object? _tryDecodeJson(String raw, String settingKey) {
    try {
      return jsonDecode(raw);
    } on FormatException catch (error) {
      developer.log(
        'Malformed JSON for setting "$settingKey"; using fallback.',
        name: 'AppSettingsReader',
        error: error,
      );
      return null;
    }
  }

  static Future<int> readIntSetting(
    CatalogDao dao,
    String key,
    int fallback,
  ) async {
    final raw = await dao.getSettingValue(key);
    if (raw == null || raw.isEmpty) return fallback;
    final decoded = _tryDecodeJson(raw, key);
    if (decoded is num) return decoded.toInt();
    if (decoded is String) return int.tryParse(decoded) ?? fallback;
    return fallback;
  }

  static Future<int> getDisplayDeliveryFeePiasters(CatalogDao dao) =>
      readIntSetting(
        dao,
        'delivery_fee_piasters',
        AppConstants.standardDeliveryFeePiasters,
      );

  static Future<int> getDisplayColdPackagingFeePiasters(CatalogDao dao) =>
      readIntSetting(
        dao,
        'cold_packaging_fee_piasters',
        AppConstants.coldPackagingFeePiasters,
      );

  static Stream<List<String>> watchPopularSearchTags(
    CatalogDao dao, {
    required bool isArabic,
    required List<String> fallback,
  }) {
    return dao.watchSettingValue('popular_search_tags').map((raw) {
      if (raw == null || raw.isEmpty) return fallback;
      final decoded = _tryDecodeJson(raw, 'popular_search_tags');
      if (decoded is Map) {
        final langKey = isArabic ? 'ar' : 'en';
        final list = decoded[langKey] ?? decoded['en'];
        if (list is List) {
          final tags = list
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList();
          if (tags.isNotEmpty) return tags;
        }
      }
      return fallback;
    });
  }

  static Stream<String> watchMorningDeliveryText(
    CatalogDao dao, {
    required bool isArabic,
    required String fallback,
  }) {
    return dao.watchSettingValue('morning_delivery_text').map((raw) {
      if (raw == null || raw.isEmpty) return fallback;
      final decoded = _tryDecodeJson(raw, 'morning_delivery_text');
      if (decoded is Map) {
        final text =
            (isArabic ? decoded['ar'] : decoded['en'])?.toString().trim() ?? '';
        if (text.isNotEmpty) return text;
      }
      return fallback;
    });
  }

  static Stream<({String title, String description})> watchDairyTagline(
    CatalogDao dao, {
    required bool isArabic,
    required AppStrings fallbackStrings,
  }) {
    final fallback = (
      title: fallbackStrings.dairyTagline,
      description: fallbackStrings.dairyDescriptionBanner,
    );
    return dao.watchSettingValue('dairy_tagline').map((raw) {
      if (raw == null || raw.isEmpty) return fallback;
      final decoded = _tryDecodeJson(raw, 'dairy_tagline');
      if (decoded is Map) {
        final title =
            (isArabic ? decoded['title_ar'] : decoded['title_en'])
                ?.toString()
                .trim() ??
            '';
        final desc =
            (isArabic ? decoded['description_ar'] : decoded['description_en'])
                ?.toString()
                .trim() ??
            '';
        return (
          title: title.isNotEmpty ? title : fallback.title,
          description: desc.isNotEmpty ? desc : fallback.description,
        );
      }
      return fallback;
    });
  }
}
