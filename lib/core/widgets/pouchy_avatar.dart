import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Circular Pouchy mascot avatar with an optional warm mint/gold halo.
class PouchyAvatar extends StatelessWidget {
  const PouchyAvatar({super.key, this.size = 40, this.showGlow = false});

  final double size;
  final bool showGlow;

  static const assetPath = 'assets/images/pouchy_logo.png';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ringColor = isDark
        ? AppColors.primaryMintDark
        : AppColors.primaryMintLight;
    final haloBg = isDark
        ? AppColors.primaryDeepTealLight
        : AppColors.ribbonCreamLight;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: haloBg,
        border: Border.all(color: ringColor, width: showGlow ? 3 : 1.5),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: ringColor.withValues(alpha: 0.45),
                  blurRadius: 24,
                  spreadRadius: 4,
                ),
              ]
            : null,
      ),
      child: ClipOval(
        child: Image.asset(
          assetPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
