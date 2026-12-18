import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../constants/app_spacing.dart';

/// Couverture avec placeholder de chargement et couverture de secours.
/// La largeur est fournie par le parent ; la hauteur suit le ratio.
class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.url,
    this.radius = AppRadius.cover,
    this.aspectRatio = 2 / 3,
    this.overlay,
  });

  final String? url;
  final double radius;
  final double aspectRatio;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final hasUrl = url != null && url!.isNotEmpty;
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasUrl)
              CachedNetworkImage(
                imageUrl: url!,
                fit: BoxFit.cover,
                fadeInDuration: const Duration(milliseconds: 200),
                placeholder: (_, __) => const ColoredBox(color: AppColors.cardSecondary),
                errorWidget: (_, __, ___) => const _FallbackCover(),
              )
            else
              const _FallbackCover(),
            if (overlay != null) overlay!,
          ],
        ),
      ),
    );
  }
}

class _FallbackCover extends StatelessWidget {
  const _FallbackCover();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3A3C5A), Color(0xFF1D1E28)],
        ),
      ),
      child: Center(
        child: Icon(Icons.menu_book_rounded, color: AppColors.lavender, size: 32),
      ),
    );
  }
}
