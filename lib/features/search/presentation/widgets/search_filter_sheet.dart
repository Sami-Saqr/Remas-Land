import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';

/// Filter parameters returned from [SearchFilterSheet].
class SearchFilterOptions {
  const SearchFilterOptions({
    this.category,
    this.minPriceEgp,
    this.maxPriceEgp,
    this.sortBy = SearchSortOption.popular,
  });

  final String? category;
  final double? minPriceEgp;
  final double? maxPriceEgp;
  final SearchSortOption sortBy;

  bool get isActive =>
      category != null ||
      minPriceEgp != null ||
      maxPriceEgp != null ||
      sortBy != SearchSortOption.popular;

  SearchFilterOptions copyWith({
    String? category,
    bool clearCategory = false,
    double? minPriceEgp,
    bool clearMinPrice = false,
    double? maxPriceEgp,
    bool clearMaxPrice = false,
    SearchSortOption? sortBy,
  }) {
    return SearchFilterOptions(
      category: clearCategory ? null : (category ?? this.category),
      minPriceEgp: clearMinPrice ? null : (minPriceEgp ?? this.minPriceEgp),
      maxPriceEgp: clearMaxPrice ? null : (maxPriceEgp ?? this.maxPriceEgp),
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

enum SearchSortOption { popular, priceLowToHigh, newest }

/// Filter bottom sheet matching Figma node 250:2753.
class SearchFilterSheet extends StatefulWidget {
  const SearchFilterSheet({
    required this.initial,
    required this.resultCountCalculator,
    super.key,
  });

  final SearchFilterOptions initial;
  final int Function(SearchFilterOptions options) resultCountCalculator;

  @override
  State<SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<SearchFilterSheet> {
  static const List<String> _categories = ['Milk', 'Rayeb', 'Cheese', 'Yogurt'];

  late SearchFilterOptions _current;
  late final TextEditingController _minController;
  late final TextEditingController _maxController;

  @override
  void initState() {
    super.initState();
    _current = widget.initial;
    _minController = TextEditingController(
      text: widget.initial.minPriceEgp?.toStringAsFixed(0) ?? '20',
    );
    _maxController = TextEditingController(
      text: widget.initial.maxPriceEgp?.toStringAsFixed(0) ?? '60',
    );
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  void _updatePriceRange() {
    final minVal = double.tryParse(_minController.text.trim());
    final maxVal = double.tryParse(_maxController.text.trim());
    setState(() {
      _current = _current.copyWith(
        minPriceEgp: minVal,
        clearMinPrice: minVal == null,
        maxPriceEgp: maxVal,
        clearMaxPrice: maxVal == null,
      );
    });
  }

  void _reset() {
    _minController.clear();
    _maxController.clear();
    setState(() => _current = const SearchFilterOptions());
  }

  String _catLabel(String cat, bool isAr) {
    if (!isAr) return cat;
    return switch (cat) {
      'Milk' => 'حليب',
      'Rayeb' => 'رايب',
      'Cheese' => 'أجبان',
      'Yogurt' => 'زبادي',
      _ => cat,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;
    final isAr = context.isArabic;
    final resultCount = widget.resultCountCalculator(_current);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      child: Container(
        padding: EdgeInsets.fromLTRB(
          24,
          12,
          24,
          MediaQuery.viewInsetsOf(context).bottom +
              MediaQuery.paddingOf(context).bottom +
              20,
        ),
        decoration: BoxDecoration(
          color: isDark ? colors.surface : AppColors.figmaCardBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.authGreen100,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isAr ? 'تصفية النتائج' : 'Filter',
                    style: AppTypography.sectionTitle.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? colors.inkPrimary
                          : AppColors.authGreen500,
                    ),
                  ),
                  GestureDetector(
                    onTap: _reset,
                    child: Text(
                      isAr ? 'إعادة ضبط' : 'Reset',
                      style: AppTypography.caption.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? colors.inkSecondary
                            : AppColors.authGreen500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                isAr ? 'القسم' : 'Category',
                style: AppTypography.caption.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? colors.inkSecondary : AppColors.authGreen300,
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (int i = 0; i < _categories.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      _FilterOptionChip(
                        label: _catLabel(_categories[i], isAr),
                        selected: _current.category == _categories[i],
                        onTap: () => setState(() {
                          final cat = _categories[i];
                          final selected = _current.category == cat;
                          _current = _current.copyWith(
                            category: selected ? null : cat,
                            clearCategory: selected,
                          );
                        }),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isAr ? 'نطاق السعر' : 'Price Range',
                style: AppTypography.caption.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? colors.inkPrimary : AppColors.authGreen500,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _PriceInputPill(
                      controller: _minController,
                      hint: '20',
                      onChanged: (_) => _updatePriceRange(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      isAr ? 'إلى' : 'to',
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? colors.inkPrimary
                            : AppColors.authGreen500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _PriceInputPill(
                      controller: _maxController,
                      hint: '60',
                      onChanged: (_) => _updatePriceRange(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                isAr ? 'الترتيب حسب' : 'sorted by',
                style: AppTypography.caption.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? colors.inkSecondary : AppColors.authGreen300,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _FilterOptionChip(
                    label: isAr ? 'الأكثر طلباً' : 'Popular',
                    selected: _current.sortBy == SearchSortOption.popular,
                    onTap: () => setState(
                      () => _current = _current.copyWith(
                        sortBy: SearchSortOption.popular,
                      ),
                    ),
                  ),
                  _FilterOptionChip(
                    label: isAr
                        ? 'السعر: من الأقل للأعلى'
                        : 'Price: low to high',
                    selected:
                        _current.sortBy == SearchSortOption.priceLowToHigh,
                    onTap: () => setState(
                      () => _current = _current.copyWith(
                        sortBy: SearchSortOption.priceLowToHigh,
                      ),
                    ),
                  ),
                  _FilterOptionChip(
                    label: isAr ? 'الأحدث' : 'Newest',
                    selected: _current.sortBy == SearchSortOption.newest,
                    onTap: () => setState(
                      () => _current = _current.copyWith(
                        sortBy: SearchSortOption.newest,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(_current),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.authGreen500,
                    foregroundColor: AppColors.figmaBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(32),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    isAr
                        ? 'عرض $resultCount نتيجة'
                        : 'Show $resultCount results',
                    style: AppTypography.bodySemiBold.copyWith(
                      color: AppColors.figmaBg,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterOptionChip extends StatelessWidget {
  const _FilterOptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.authGreen500
              : (isDark ? colors.surfaceTint : AppColors.figmaCardBg),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? AppColors.authGreen500
                : AppColors.authGreen200.withValues(alpha: 0.6),
          ),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: AppTypography.caption.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: selected
                  ? AppColors.figmaBg
                  : (isDark ? colors.inkPrimary : AppColors.authGreen500),
            ),
          ),
        ),
      ),
    );
  }
}

class _PriceInputPill extends StatelessWidget {
  const _PriceInputPill({
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? colors.authInputBg : AppColors.authGreen200Bg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? colors.authInputBorder : AppColors.authGreen200,
          width: 0.8,
        ),
      ),
      alignment: AlignmentDirectional.centerStart,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        onChanged: onChanged,
        style: AppTypography.bodyMedium.copyWith(
          color: isDark ? colors.inkPrimary : AppColors.authGreen500,
          fontSize: 13,
        ),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          hintText: hint,
          hintStyle: AppTypography.bodyMedium.copyWith(
            color: AppColors.authGreen300,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
