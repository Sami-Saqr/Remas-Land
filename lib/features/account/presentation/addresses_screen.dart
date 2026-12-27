import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/domain/account_entity.dart';
import 'package:remas_land/features/account/presentation/add_address_screen.dart';
import 'package:remas_land/features/account/presentation/bloc/account_bloc.dart';
import 'package:remas_land/features/account/presentation/choose_location_map_screen.dart';

/// Choose Location / Saved Addresses screen matching Figma node 191:3649.
class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  void _openMapPicker(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ChooseLocationMapScreen(),
      ),
    );
  }

  void _openEditAddress(BuildContext context, AddressEntity address) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddAddressScreen(initialAddress: address),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const AppBrandHeader(showBackButton: true),
            const SizedBox(height: 10),
            Expanded(
              child: BlocBuilder<AccountBloc, AccountState>(
                builder: (context, state) {
                  if (state.status == AccountStatus.error &&
                      state.addresses.isEmpty) {
                    return AppErrorView(
                      onRetry: () => context
                          .read<AccountBloc>()
                          .add(const AccountStarted()),
                    );
                  }
                  if ((state.status == AccountStatus.initial ||
                          state.status == AccountStatus.loading) &&
                      state.addresses.isEmpty) {
                    return const AppLoadingView();
                  }

                  final addresses = state.addresses;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 36),
                    child: Column(
                      children: [
                        if (addresses.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 32),
                            child: AppEmptyView(
                              title: strings.noDestinationTitle,
                              message: strings.noDestinationMessage,
                            ),
                          )
                        else
                          for (final address in addresses) ...[
                            _SavedAddressCard(
                              address: address,
                              onSelect: () {
                                context
                                    .read<AccountBloc>()
                                    .add(AccountDefaultAddressSet(address.id));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      strings.deliveringToNotice(
                                        address.shortDisplay,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              onEdit: () => _openEditAddress(context, address),
                              onDelete: () => context
                                  .read<AccountBloc>()
                                  .add(AccountAddressDeleted(address.id)),
                            ),
                            const SizedBox(height: 10),
                          ],
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () => _openMapPicker(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.authGreen500,
                              foregroundColor: AppColors.figmaBg,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(32),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              context.isArabic
                                  ? 'إضافة عنوان جديد'
                                  : 'Add New Address',
                              style: AppTypography.bodySemiBold.copyWith(
                                fontSize: 15,
                                color: AppColors.figmaBg,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          context.isArabic
                              ? 'نوصل إلى جميع أنحاء مصر'
                              : 'we deliver everywhere in Egypt',
                          textAlign: TextAlign.center,
                          style: AppTypography.micro.copyWith(
                            fontSize: 10,
                            color: isDark
                                ? colors.inkMuted
                                : AppColors.inkPureBlack,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.isArabic
                              ? 'سلسلة تبريد محفوظة من ثلاجتنا حتى باب منزلك.'
                              : 'Cold chain kept from our fridge to your door.',
                          textAlign: TextAlign.center,
                          style: AppTypography.micro.copyWith(
                            fontSize: 10,
                            color: isDark
                                ? colors.inkMuted
                                : AppColors.inkPureBlack,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedAddressCard extends StatelessWidget {
  const _SavedAddressCard({
    required this.address,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
  });

  final AddressEntity address;
  final VoidCallback onSelect;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return GestureDetector(
      onTap: onSelect,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? colors.border : AppColors.authGreen200,
            width: 0.8,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: address.isDefault
                      ? AppColors.authGreen200
                      : AppColors.authGreen500,
                  width: 1.5,
                ),
                color: address.isDefault
                    ? AppColors.authGreen200Bg
                    : Colors.transparent,
              ),
              alignment: Alignment.center,
              child: address.isDefault
                  ? Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: AppColors.authGreen500,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.location_on_outlined,
              size: 20,
              color: isDark ? colors.inkPrimary : AppColors.authGreen500,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        address.label,
                        style: AppTypography.bodySemiBold.copyWith(
                          fontSize: 14,
                          color: isDark
                              ? colors.inkPrimary
                              : AppColors.authGreen500,
                        ),
                      ),
                      if (address.isDefault) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.authGreen500,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            context.strings.defaultBadgeLabel,
                            style: AppTypography.micro.copyWith(
                              fontSize: 9,
                              color: AppColors.figmaBg,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${address.area}, ${address.street}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.micro.copyWith(
                      fontSize: 10,
                      color: isDark
                          ? colors.inkSecondary
                          : AppColors.authGreen300,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: onEdit,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  Icons.edit_outlined,
                  size: 19,
                  color: isDark ? colors.inkPrimary : AppColors.authGreen500,
                ),
              ),
            ),
            GestureDetector(
              onTap: onDelete,
              behavior: HitTestBehavior.opaque,
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: AppColors.authForgotRed,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
