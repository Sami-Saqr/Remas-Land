import 'package:intl/intl.dart';

import 'package:remas_land/core/constants/app_constants.dart';
import 'package:remas_land/core/constants/app_strings.dart';

/// Currency (piasters -> EGP) and date formatting helpers for Remas Land.
abstract final class AppFormatters {
  static final NumberFormat _groupedFormat = NumberFormat('#,##0.00', 'en_US');
  static final NumberFormat _compactFormat = NumberFormat('0.00', 'en_US');
  static final DateFormat _dateTimeFormat = DateFormat('MMM d, hh:mm a');

  static const List<String> _monthsEn = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _monthsAr = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  /// Converts integer piasters to EGP decimal amount.
  static double piastersToEgp(int piasters) =>
      piasters / AppConstants.piastersPerEgp;

  /// Formats integer piasters with thousands separators (e.g. `1,250.00`).
  static String formatGroupedPiasters(int piasters) =>
      _groupedFormat.format(piastersToEgp(piasters));

  /// Formats integer piasters without grouping (e.g. `48.00`).
  static String formatPiasters(int piasters) =>
      _compactFormat.format(piastersToEgp(piasters));

  /// Formats integer piasters with currency suffix (e.g. `48.00 EGP` or `48.00 ج.م`).
  static String formatPricePiasters(int piasters, {bool isArabic = false}) {
    final currency = isArabic
        ? AppStrings.ar.currencyCode
        : AppStrings.en.currencyCode;
    return '${formatPiasters(piasters)} $currency';
  }

  /// Formats a signed wallet transaction amount (e.g. `+ EGP 500.00` or `- EGP 245.00`).
  static String formatSignedWalletPiasters(
    int piasters, {
    bool isArabic = false,
  }) {
    final sign = piasters >= 0 ? '+' : '-';
    final absFormatted = formatGroupedPiasters(piasters.abs());
    final currency = isArabic
        ? AppStrings.ar.currencyCode
        : AppStrings.en.currencyCode;
    return '$sign $currency $absFormatted';
  }

  /// Formats a DateTime into a concise local display string.
  static String formatDateTime(DateTime dateTime, {bool isArabic = false}) {
    if (!isArabic) return _dateTimeFormat.format(dateTime);
    final month = _monthsAr[dateTime.month - 1];
    final period = dateTime.hour >= 12 ? 'م' : 'ص';
    final hour12 = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '${dateTime.day} $month، $hour12:$minute $period';
  }

  /// Formats a DateTime into a compact card timestamp.
  static String formatShortDateTime(
    DateTime dateTime, {
    bool isArabic = false,
  }) {
    final month = (isArabic ? _monthsAr : _monthsEn)[dateTime.month - 1];
    final period = isArabic
        ? (dateTime.hour >= 12 ? 'م' : 'ص')
        : (dateTime.hour >= 12 ? 'pm' : 'am');
    final hour12 = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return isArabic
        ? '${dateTime.day} $month • $hour12:$minute $period'
        : '$month ${dateTime.day} • $hour12:$minute$period';
  }
}
