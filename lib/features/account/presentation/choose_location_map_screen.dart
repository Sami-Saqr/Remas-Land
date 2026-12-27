import 'package:flutter/material.dart';

import 'package:remas_land/app/theme/app_theme.dart';
import 'package:remas_land/core/constants/app_assets.dart';
import 'package:remas_land/core/constants/app_strings.dart';
import 'package:remas_land/core/widgets/widgets.dart';
import 'package:remas_land/features/account/presentation/add_address_screen.dart';

/// Map pin location picker matching Figma node 189:2713.
class ChooseLocationMapScreen extends StatefulWidget {
  const ChooseLocationMapScreen({super.key});

  @override
  State<ChooseLocationMapScreen> createState() =>
      _ChooseLocationMapScreenState();
}

class _ChooseLocationMapScreenState extends State<ChooseLocationMapScreen> {
  Alignment _pinAlignment = const Alignment(-0.15, -0.02);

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
            const AppBrandHeader(showBackButton: true),
            const SizedBox(height: 6),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return GestureDetector(
                    onTapDown: (details) {
                      final dx =
                          (details.localPosition.dx / constraints.maxWidth) *
                                  2 -
                              1;
                      final dy =
                          (details.localPosition.dy / constraints.maxHeight) *
                                  2 -
                              1;
                      setState(
                        () => _pinAlignment = Alignment(
                          dx.clamp(-0.85, 0.85),
                          dy.clamp(-0.85, 0.7),
                        ),
                      );
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          AppAssets.cairoMapPreview,
                          fit: BoxFit.cover,
                        ),
                        AnimatedAlign(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          alignment: _pinAlignment,
                          child: const Icon(
                            Icons.location_on_rounded,
                            size: 46,
                            color: Color(0xFFB71C1C),
                          ),
                        ),
                        Positioned(
                          left: 48,
                          right: 48,
                          bottom: 36,
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const AddAddressScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.location_on_outlined,
                                size: 20,
                                color: AppColors.figmaBg,
                              ),
                              label: Text(
                                context.isArabic
                                    ? 'اختر موقعك'
                                    : 'Choose your location',
                                style: AppTypography.bodySemiBold.copyWith(
                                  fontSize: 13,
                                  color: AppColors.figmaBg,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.authGreen500,
                                foregroundColor: AppColors.figmaBg,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(32),
                                ),
                                elevation: 4,
                              ),
                            ),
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
