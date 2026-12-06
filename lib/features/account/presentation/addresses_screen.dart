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
    final labelController = TextEditingController(text: 'Home');
    final streetController = TextEditingController();
    final areaController = TextEditingController();
    final cityController = TextEditingController(text: 'Cairo');
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.addDestinationDialogTitle),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: labelController,
                  decoration: const InputDecoration(
                    labelText: 'Label (Home/Work)',
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? AppStrings.requiredField
                      : null,
                ),
                TextFormField(
                  controller: areaController,
                  decoration: const InputDecoration(
                    labelText: 'Area (e.g. Maadi)',
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? AppStrings.requiredField
                      : null,
                ),
                TextFormField(
                  controller: streetController,
                  decoration: const InputDecoration(
                    labelText: 'Street / Building',
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? AppStrings.requiredField
                      : null,
                ),
                TextFormField(
                  controller: cityController,
                  decoration: const InputDecoration(labelText: 'City'),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? AppStrings.requiredField
                      : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text(AppStrings.save),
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
        etaText: '25-35 mins',
        isDefault: true,
      );
      if (context.mounted) {
        context.read<AccountBloc>().add(AccountAddressSaved(newAddress));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Destination updated to ${newAddress.area}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        title: const Text(AppStrings.deliveryAddressesTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        onPressed: () => _showAddAddressDialog(context),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text(AppStrings.addDestinationButton),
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
              title: AppStrings.noDestinationTitle,
              message: AppStrings.noDestinationMessage,
              actionLabel: AppStrings.addDestinationButton,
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
                      content: Text('Delivering to ${address.shortDisplay}'),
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
                          ? AppColors.primary
                          : AppColors.inkMuted,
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
                                style: AppTypography.bodySemiBold,
                              ),
                              if (address.isDefault) ...[
                                const SizedBox(width: AppSpacing.sm),
                                const AppBadge(
                                  label: AppStrings.defaultBadgeLabel,
                                  tone: AppBadgeTone.softBlue,
                                  pill: true,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            address.shortDisplay,
                            style: AppTypography.bodyMedium,
                          ),
                          Text(address.city, style: AppTypography.caption),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.error,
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
