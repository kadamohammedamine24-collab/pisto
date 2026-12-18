import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../providers/audio_controller.dart';
import '../providers/audio_state.dart';

class SleepTimerSheet extends ConsumerWidget {
  const SleepTimerSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        builder: (_) => const SleepTimerSheet(),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(audioControllerProvider.select((s) => s.sleep));
    final hasBook = ref.watch(audioControllerProvider.select((s) => s.book != null));
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 4),
            child: Text('Minuteur de sommeil', style: AppTypography.sectionTitle()),
          ),
          if (!hasBook)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                'Lancez une lecture pour activer le minuteur.',
                style: AppTypography.sans(size: 12, color: AppColors.textMuted),
              ),
            ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final option in SleepTimerOption.values)
                  ListTile(
                    enabled: hasBook || option == SleepTimerOption.off,
                    title: Text(option.label, style: AppTypography.sans(size: 15, weight: FontWeight.w600)),
                    trailing: option == current
                        ? const Icon(Icons.check_circle_rounded, color: AppColors.lavender)
                        : null,
                    onTap: () {
                      ref.read(audioControllerProvider.notifier).setSleep(option);
                      Navigator.of(context).pop();
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
