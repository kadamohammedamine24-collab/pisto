import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/book_cover.dart';
import '../providers/audio_controller.dart';
import 'chapter_list_sheet.dart';

/// Mini lecteur persistant : placé au-dessus de la barre de navigation (hors de
/// la zone de contenu, donc sans chevauchement).
class MiniAudioPlayer extends ConsumerWidget {
  const MiniAudioPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(audioControllerProvider.select((s) => s.book));

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      alignment: Alignment.bottomCenter,
      child: book == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Material(
                color: AppColors.cardPrimary,
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.pushNamed(AppRoutes.player),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 8, 6, 6),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 42,
                              child: BookCover(url: book.coverUrl, radius: 10, aspectRatio: 1),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    book.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.sans(size: 13.5, weight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    book.author,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.sans(size: 11.5, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            const _SpeedLabel(),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: 'Chapitres',
                              onPressed: () => ChapterListSheet.show(context, book),
                              icon: const Icon(Icons.format_list_bulleted_rounded, size: 22),
                              color: AppColors.textSecondary,
                            ),
                            const _PlayPauseButton(),
                          ],
                        ),
                      ),
                      const _MiniProgress(),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _SpeedLabel extends ConsumerWidget {
  const _SpeedLabel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final speed = ref.watch(audioControllerProvider.select((s) => s.speed));
    return Text(
      formatSpeed(speed),
      style: AppTypography.sans(size: 12, weight: FontWeight.w800, color: AppColors.lavender),
    );
  }
}

class _PlayPauseButton extends ConsumerWidget {
  const _PlayPauseButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playing = ref.watch(audioControllerProvider.select((s) => s.playing));
    final loading = ref.watch(audioControllerProvider.select((s) => s.loading));
    return Material(
      color: AppColors.lavender,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => ref.read(audioControllerProvider.notifier).togglePlay(),
        child: SizedBox(
          width: 42,
          height: 42,
          child: loading && !playing
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(strokeWidth: 2.2, color: AppColors.onAccent),
                )
              : Icon(
                  playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: AppColors.onAccent,
                  size: 26,
                ),
        ),
      ),
    );
  }
}

class _MiniProgress extends ConsumerWidget {
  const _MiniProgress();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(audioControllerProvider.select((s) {
      final total = s.duration > Duration.zero ? s.duration : (s.book?.duration ?? Duration.zero);
      return total.inMilliseconds <= 0
          ? 0.0
          : (s.position.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
    }));
    return LinearProgressIndicator(
      value: value,
      minHeight: 3,
      backgroundColor: AppColors.track,
      color: AppColors.lavender,
    );
  }
}
