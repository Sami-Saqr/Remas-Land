import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/cart/presentation/widgets/cart_empty_view_widget.dart';
import 'package:remas_land/features/cart/presentation/widgets/cart_filled_view_widget.dart';

/// Cart screen matching Figma nodes 185:837, 268:3898 (filled) and 236:1544 (empty).
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? colors.scaffoldBg : AppColors.figmaBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const AppBrandHeader(),
            Expanded(
              child: BlocBuilder<CartBloc, CartState>(
                builder: (context, state) {
                  if (state.status == CartStatus.error &&
                      state.summary == null) {
                    return AppErrorView(
                      onRetry: () =>
                          context.read<CartBloc>().add(const CartStarted()),
                    );
                  }

                  final summary = state.summary;
                  if (summary == null) {
                    return const AppLoadingView();
                  }

                  if (summary.items.isEmpty) {
                    return const CartEmptyViewWidget();
                  }
                  return CartFilledViewWidget(summary: summary);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
