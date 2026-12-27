import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/domain/account_entity.dart';
import 'package:remas_land/features/account/presentation/bloc/account_bloc.dart';

/// Add/Edit Address Info form matching Figma node 249:2324.
class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({this.initialAddress, super.key});

  final AddressEntity? initialAddress;

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  static const List<String> _labels = ['Home', 'work', 'Other'];

  String _labelText(String label, bool isAr) {
    if (!isAr) return label;
    return switch (label) {
      'Home' => 'المنزل',
      'work' => 'العمل',
      _ => 'أخرى',
    };
  }

  late String _selectedLabel;
  late final TextEditingController _nameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _streetController;
  late final TextEditingController _floorController;
  late final TextEditingController _areaController;
  late final TextEditingController _notesController;
  late bool _isDefault;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialAddress;
    _selectedLabel =
        _labels.contains(initial?.label) ? initial!.label : _labels.first;
    _nameController = TextEditingController();
    _mobileController = TextEditingController();
    _streetController = TextEditingController(text: initial?.street ?? '');
    _floorController = TextEditingController();
    _areaController = TextEditingController(text: initial?.area ?? 'cairo');
    _notesController = TextEditingController();
    _isDefault = initial?.isDefault ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _streetController.dispose();
    _floorController.dispose();
    _areaController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    final street = _streetController.text.trim();
    final area = _areaController.text.trim();
    if (street.isEmpty && area.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.strings.requiredField)),
      );
      return;
    }

    final address = AddressEntity(
      id: widget.initialAddress?.id ??
          'addr_${DateTime.now().millisecondsSinceEpoch}',
      label: _selectedLabel,
      street: street.isNotEmpty ? street : '26th of July st',
      area: area.isNotEmpty ? area : 'Cairo',
      city: 'Egypt',
      etaText: context.strings.addressDefaultEta,
      isDefault: _isDefault,
    );
    context.read<AccountBloc>().add(AccountAddressSaved(address));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    final isAr = context.isArabic;
    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppBrandHeader(showBackButton: true),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  isAr ? 'إضافة عنوان' : 'Add address',
                  style: AppTypography.sectionTitle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: _labels.map((label) {
                        final selected = _selectedLabel == label;
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(end: 10),
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedLabel = label),
                            child: Container(
                              height: 36,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 18),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.authGreen500
                                    : (isDark
                                        ? colors.surface
                                        : AppColors.figmaCardBg),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                _labelText(label, isAr),
                                style: AppTypography.caption.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: selected
                                      ? AppColors.figmaBg
                                      : (isDark
                                          ? colors.inkPrimary
                                          : AppColors.authGreen500),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    _LabeledPillField(
                      label: isAr ? 'الاسم بالكامل' : 'full name',
                      hint: context.strings.yourNameHint,
                      controller: _nameController,
                    ),
                    const SizedBox(height: 12),
                    _LabeledPillField(
                      label: context.strings.phoneNumberLabel,
                      hint: '010*******',
                      controller: _mobileController,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),
                    _LabeledPillField(
                      label: isAr
                          ? 'الشارع والمبنى'
                          : 'street and building',
                      hint: isAr
                          ? 'شارع ٢٦ يوليو، مبنى ١٢'
                          : '26th of July st, Building 12',
                      controller: _streetController,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _LabeledPillField(
                            label: isAr ? 'الدور / الشقة' : 'floor / apt',
                            hint: '2/7',
                            controller: _floorController,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _LabeledPillField(
                            label: isAr ? 'المنطقة' : 'Area',
                            hint: isAr ? 'القاهرة' : 'cairo',
                            controller: _areaController,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _LabeledPillField(
                      label: isAr
                          ? 'ملاحظات للمندوب (اختياري)'
                          : 'Notes for the deliver (Optional)',
                      hint: isAr ? 'ملاحظاتك' : 'your notes',
                      controller: _notesController,
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? colors.authInputBg
                            : AppColors.authGreen200Bg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDark
                              ? colors.authInputBorder
                              : AppColors.authGreen200,
                          width: 0.7,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isAr ? 'تعيين كافتراضي' : 'set as default',
                                  style: AppTypography.bodySemiBold.copyWith(
                                    fontSize: 13,
                                    color: isDark
                                        ? colors.inkPrimary
                                        : AppColors.authGreen300,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isAr
                                      ? 'يُستخدم أولاً عند إتمام الطلب'
                                      : 'Used first at checkout',
                                  style: AppTypography.micro.copyWith(
                                    fontSize: 10,
                                    color: isDark
                                        ? colors.inkMuted
                                        : AppColors.authGreen300,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: _isDefault,
                            activeTrackColor: AppColors.authGreen500,
                            activeThumbColor: AppColors.onPrimary,
                            onChanged: (v) => setState(() => _isDefault = v),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.authGreen500,
                          foregroundColor: AppColors.figmaBg,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          isAr ? 'حفظ العنوان' : 'Save Address',
                          style: AppTypography.bodySemiBold.copyWith(
                            fontSize: 15,
                            color: AppColors.figmaBg,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LabeledPillField extends StatelessWidget {
  const _LabeledPillField({
    required this.label,
    required this.hint,
    required this.controller,
    this.keyboardType,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isDark ? colors.inkPrimary : AppColors.inkPureBlack,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isDark ? colors.authInputBg : AppColors.authGreen200Bg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? colors.authInputBorder : AppColors.authGreen200,
              width: 0.7,
            ),
          ),
          alignment: AlignmentDirectional.centerStart,
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 13,
              color: isDark ? colors.inkPrimary : AppColors.authGreen500,
            ),
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              hintText: hint,
              hintStyle: AppTypography.bodyMedium.copyWith(
                fontSize: 13,
                color: AppColors.authGreen300,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
