import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/domain/account_entity.dart';
import 'package:remas_land/features/account/presentation/bloc/account_bloc.dart';

/// Delivery addresses management screen: select default, add new, or delete.
class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  Future<void> _showAddAddressDialog(BuildContext context) async {
    final strings = context.strings;
    final labelController =
        TextEditingController(text: strings.addressDefaultLabel);
    final streetController = TextEditingController();
    final areaController = TextEditingController();
    final cityController =
        TextEditingController(text: strings.addressDefaultCity);
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.addDestinationDialogTitle),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: labelController,
                  decoration: InputDecoration(
                    labelText: strings.addressLabelHint,
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? strings.requiredField
                      : null,
                ),
                TextFormField(
                  controller: areaController,
                  decoration: InputDecoration(
                    labelText: strings.addressAreaHint,
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? strings.requiredField
                      : null,
                ),
                TextFormField(
                  controller: streetController,
                  decoration: InputDecoration(
                    labelText: strings.addressStreetHint,
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? strings.requiredField
                      : null,
                ),
                TextFormField(
                  controller: cityController,
                  decoration: InputDecoration(labelText: strings.addressCityHint),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? strings.requiredField
                      : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: Text(strings.save),
          ),
        ],
      ),
    );

    if (saved == true) {
      final newAddress = AddressEntity(
        id: 'addr_${DateTime.now().millisecondsSinceEpoch}',
        label: labelController.text.trim(),
        street: streetController.text.trim(),
        area: areaController.text.trim(),
        city: cityController.text.trim(),
        etaText: strings.addressDefaultEta,
        isDefault: true,
      );
      if (context.mounted) {
        context.read<AccountBloc>().add(AccountAddressSaved(newAddress));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(strings.destinationUpdatedNotice(newAddress.area)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.navBarBg,
        foregroundColor: AppColors.onPrimary,
        title: Text(strings.deliveryAddressesTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: colors.brandPrimary,
        foregroundColor: AppColors.onPrimary,
        onPressed: () => _showAddAddressDialog(context),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: Text(strings.addDestinationButton),
      ),
      body: BlocBuilder<AccountBloc, AccountState>(
        builder: (context, state) {
          if (state.status == AccountStatus.error && state.addresses.isEmpty) {
            return AppErrorView(
              onRetry: () =>
                  context.read<AccountBloc>().add(const AccountStarted()),
            );
          }
          if ((state.status == AccountStatus.initial ||
                  state.status == AccountStatus.loading) &&
              state.addresses.isEmpty) {
            return const AppLoadingView();
          }

          final addresses = state.addresses;
          if (addresses.isEmpty) {
            return AppEmptyView(
              title: strings.noDestinationTitle,
              message: strings.noDestinationMessage,
              actionLabel: strings.addDestinationButton,
              onAction: () => _showAddAddressDialog(context),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.fabClearance,
            ),
            itemCount: addresses.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final address = addresses[index];
              return AppCard(
                onTap: () {
                  context
                      .read<AccountBloc>()
                      .add(AccountDefaultAddressSet(address.id));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        strings.deliveringToNotice(address.shortDisplay),
                      ),
                    ),
                  );
                },
                padding: AppSpacing.cardPaddingLg,
                child: Row(
                  children: [
                    Icon(
                      address.isDefault
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: address.isDefault
                          ? colors.accentPrimary
                          : colors.inkMuted,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                address.label,
                                style: AppTypography.bodySemiBold.copyWith(
                                  color: colors.inkPrimary,
                                ),
                              ),
                              if (address.isDefault) ...[
                                const SizedBox(width: AppSpacing.sm),
                                AppBadge(
                                  label: strings.defaultBadgeLabel,
                                  tone: AppBadgeTone.softBlue,
                                  pill: true,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            address.shortDisplay,
                            style: AppTypography.bodyMedium.copyWith(
                              color: colors.inkSecondary,
                            ),
                          ),
                          Text(
                            address.city,
                            style: AppTypography.caption.copyWith(
                              color: colors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.delete_outline,
                        color: colors.error,
                      ),
                      onPressed: () => context
                          .read<AccountBloc>()
                          .add(AccountAddressDeleted(address.id)),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
