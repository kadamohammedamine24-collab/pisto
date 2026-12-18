import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../constants/app_constants.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.compact = true});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 28.0 : 56.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.32),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.lavender, AppColors.blue],
            ),
          ),
          child: Icon(Icons.headphones_rounded, size: size * 0.58, color: AppColors.onAccent),
        ),
        if (compact) ...[
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              AppConstants.appName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.sans(size: 16, weight: FontWeight.w800),
            ),
          ),
        ],
      ],
    );
  }
}
