import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../../core/widgets/section_header.dart';
import '../../library/providers/book_providers.dart';

class TimeBasedSection extends StatelessWidget {
  const TimeBasedSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Selon votre temps disponible',
          subtitle: 'Rythme d’étude',
        ),
        const SizedBox(height: AppSpacing.m),
        const Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _TimeCard(
                icon: Icons.bolt_rounded,
                title: '< 15 min',
                subtitle: 'Synthèse Flash',
                filter: BookListFilter.flash,
              ),
            ),
            SizedBox(width: AppSpacing.s),
            Expanded(
              child: _TimeCard(
                icon: Icons.timer_rounded,
                title: '15 – 45 min',
                subtitle: 'Trajet & Pause',
                filter: BookListFilter.commute,
              ),
            ),
            SizedBox(width: AppSpacing.s),
            Expanded(
              child: _TimeCard(
                icon: Icons.psychology_rounded,
                title: '> 1 heure',
                subtitle: 'Immersion Totale',
                filter: BookListFilter.immersion,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TimeCard extends StatelessWidget {
  const _TimeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.filter,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final BookListFilter filter;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      child: Material(
        color: AppColors.cardSecondary,
        borderRadius: BorderRadius.circular(AppRadius.cardSmall),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.cardSmall),
          onTap: () => context.pushNamed(
            AppRoutes.bookList,
            pathParameters: {'filter': filter.slug},
          ),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.m),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.cardSmall),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.lavender.withOpacity(0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 20, color: AppColors.lavender),
                ),
                const SizedBox(height: AppSpacing.m),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(title, style: AppTypography.sans(size: 16, weight: FontWeight.w800)),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.sans(size: 11.5, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
