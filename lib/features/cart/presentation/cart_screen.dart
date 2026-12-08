import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/cart/presentation/widgets/cart_empty_view_widget.dart';
import 'package:remas_land/features/cart/presentation/widgets/cart_filled_view_widget.dart';

/// Cart screen wired to local SQLite cart state with empty & filled Figma views.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.scaffoldBg,
      appBar: AppBar(
        title: Text(context.strings.myCartTitle),
      ),
      body: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          if (state.status == CartStatus.error && state.summary == null) {
            return AppErrorView(
              onRetry: () => context.read<CartBloc>().add(const CartStarted()),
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
    );
  }
}
