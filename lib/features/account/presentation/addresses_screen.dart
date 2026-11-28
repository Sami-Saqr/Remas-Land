import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/domain/account_entity.dart';
import 'package:remas_land/features/account/presentation/account_provider.dart';

/// Delivery addresses management screen: select default, add new, or delete.
class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  Future<void> _showAddAddressDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final labelCtrl = TextEditingController(text: 'Home');
    final streetCtrl = TextEditingController();
    final areaCtrl = TextEditingController();
    final cityCtrl = TextEditingController(text: 'Cairo');
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Delivery Destination'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: labelCtrl,
                  decoration: const InputDecoration(labelText: 'Label (Home/Work)'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                TextFormField(
                  controller: areaCtrl,
                  decoration: const InputDecoration(labelText: 'Area (e.g. Maadi)'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                TextFormField(
                  controller: streetCtrl,
                  decoration: const InputDecoration(labelText: 'Street / Building'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                TextFormField(
                  controller: cityCtrl,
                  decoration: const InputDecoration(labelText: 'City'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true) {
      final newAddress = AddressEntity(
        id: 'addr_${DateTime.now().millisecondsSinceEpoch}',
        label: labelCtrl.text.trim(),
        street: streetCtrl.text.trim(),
        area: areaCtrl.text.trim(),
        city: cityCtrl.text.trim(),
        etaText: '25-35 mins',
        isDefault: true,
      );
      await ref.read(accountRepositoryProvider).saveAddress(newAddress);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Destination updated to ${newAddress.area}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addressesAsync = ref.watch(addressesProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        title: const Text('Delivery Addresses'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        onPressed: () => _showAddAddressDialog(context, ref),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Add Destination'),
      ),
      body: addressesAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, _) => AppErrorView(
          onRetry: () => ref.invalidate(addressesProvider),
        ),
        data: (addresses) {
          if (addresses.isEmpty) {
            return AppEmptyView(
              title: 'No destination added',
              message: 'Add your delivery destination to see it on Home.',
              actionLabel: 'Add Destination',
              onAction: () => _showAddAddressDialog(context, ref),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              96,
            ),
            itemCount: addresses.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final addr = addresses[index];
              return AppCard(
                onTap: () async {
                  await ref
                      .read(accountRepositoryProvider)
                      .setDefaultAddress(addr.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Delivering to ${addr.shortDisplay}'),
                      ),
                    );
                  }
                },
                padding: AppSpacing.cardPaddingLg,
                child: Row(
                  children: [
                    Icon(
                      addr.isDefault
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: addr.isDefault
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
                              Text(addr.label,
                                  style: AppTypography.bodySemiBold),
                              if (addr.isDefault) ...[
                                const SizedBox(width: AppSpacing.sm),
                                const AppBadge(
                                  label: 'DEFAULT',
                                  tone: AppBadgeTone.softBlue,
                                  pill: true,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(addr.shortDisplay,
                              style: AppTypography.bodyMedium),
                          Text(addr.city, style: AppTypography.caption),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: AppColors.error),
                      onPressed: () => ref
                          .read(accountRepositoryProvider)
                          .deleteAddress(addr.id),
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
