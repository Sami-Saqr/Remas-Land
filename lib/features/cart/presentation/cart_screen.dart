import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/cart_provider.dart';
import 'package:remas_land/features/cart/presentation/widgets/cart_empty_view_widget.dart';
import 'package:remas_land/features/cart/presentation/widgets/cart_filled_view_widget.dart';

/// Cart screen wired to local SQLite cart state with empty & filled Figma views.
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(cartSummaryProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text(AppStrings.myCartTitle),
      ),
      body: summaryAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, _) => AppErrorView(
          onRetry: () => ref.invalidate(cartSummaryProvider),
        ),
        data: (summary) {
          if (summary.items.isEmpty) {
            return const CartEmptyViewWidget();
          }
          return CartFilledViewWidget(summary: summary);
        },
      ),
    );
  }
}
