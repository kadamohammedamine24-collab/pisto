import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/book_cover.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/state_widgets.dart';
import '../providers/audio_controller.dart';
import '../providers/now_playing_provider.dart';
import 'chapter_list_sheet.dart';
import 'sleep_timer_sheet.dart';

class NowPlayingCard extends ConsumerWidget {
  const NowPlayingCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nowPlaying = ref.watch(nowPlayingProvider);
    return nowPlaying.when(
      loading: () => const SkeletonBox(height: 360, radius: AppRadius.card),
      error: (_, __) => const SkeletonBox(height: 120, radius: AppRadius.card),
      data: (data) => data == null ? const _NothingPlaying() : _NowPlayingBody(data: data),
    );
  }
}

class _NothingPlaying extends StatelessWidget {
  const _NothingPlaying();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardPrimary,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        children: [
          const Icon(Icons.headphones_rounded, color: AppColors.lavender, size: 36),
          const SizedBox(height: 12),
          Text('Aucune écoute en cours', style: AppTypography.sectionTitle()),
          const SizedBox(height: 6),
          Text(
            'Lancez un livre audio depuis la sélection ci-dessous pour le retrouver ici.',
            textAlign: TextAlign.center,
            style: AppTypography.body(),
          ),
        ],
      ),
    );
  }
}

class _NowPlayingBody extends ConsumerWidget {
  const _NowPlayingBody({required this.data});
  final NowPlayingData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = data.book;
    final controller = ref.read(audioControllerProvider.notifier);
    final chapterIndex = book.chapterIndexAt(data.position);
    final chapterTitle = chapterIndex >= 0 ? book.chapters[chapterIndex].title : null;
    final percent = (data.fraction * 100).round();
    final sleepLabel = ref.watch(audioControllerProvider.select((s) => s.sleep.buttonLabel));
    final subtitle = [book.author, if (book.publisher.isNotEmpty) book.publisher].join(' • ');

    return GestureDetector(
      onTap: () => context.pushNamed(AppRoutes.book, pathParameters: {'id': book.id}),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.l),
        decoration: BoxDecoration(
          color: AppColors.cardPrimary,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.blue.withOpacity(0.10),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 112,
                  child: BookCover(
                    url: book.coverUrl,
                    radius: 16,
                    overlay: Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        margin: const EdgeInsets.all(8),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.62),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$percent%',
                          style: AppTypography.sans(size: 12, weight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.l),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (book.category.isNotEmpty)
                        Text(book.category.toUpperCase(), style: AppTypography.overline()),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.lavender.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.mic_rounded, size: 13, color: AppColors.lavender),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                AppConstants.narrationLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.sans(
                                  size: 10.5,
                                  weight: FontWeight.w700,
                                  color: AppColors.lavender,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.serifTitle(size: 22),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.sans(size: 12.5, color: AppColors.textSecondary),
                      ),
                      if (chapterTitle != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          chapterTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.sans(size: 13, weight: FontWeight.w700),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.schedule_rounded, size: 14, color: AppColors.textMuted),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              formatRemaining(data.remaining),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.sans(size: 12, color: AppColors.textMuted),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.l),
            ProgressBar(
              progress: data.position > data.duration ? data.duration : data.position,
              total: data.duration,
              barHeight: 6,
              thumbRadius: 7,
              thumbGlowRadius: 16,
              baseBarColor: AppColors.track,
              progressBarColor: AppColors.lavender,
              thumbColor: AppColors.lavender,
              thumbGlowColor: AppColors.lavender.withOpacity(0.25),
              timeLabelLocation: TimeLabelLocation.none,
              onSeek: (target) => data.isLive
                  ? controller.seek(target)
                  : controller.open(book, startAt: target, autoPlay: false),
            ),
            const SizedBox(height: AppSpacing.s),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${formatClock(data.position)} écoutées',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.sans(size: 12, weight: FontWeight.w600, color: AppColors.textSecondary),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.cardSecondary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${formatSpeed(data.speed)} vitesse',
                    style: AppTypography.sans(size: 11, weight: FontWeight.w700, color: AppColors.lavender),
                  ),
                ),
                Expanded(
                  child: Text(
                    '-${formatClock(data.remaining)}',
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    style: AppTypography.sans(size: 12, weight: FontWeight.w600, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.l),
            Row(
              children: [
                Flexible(
                  flex: 3,
                  child: _TimerButton(
                    label: sleepLabel,
                    onTap: () => SleepTimerSheet.show(context),
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                _CircleIconButton(
                  icon: Icons.format_list_bulleted_rounded,
                  tooltip: 'Chapitres',
                  onTap: () => ChapterListSheet.show(context, book),
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  flex: 4,
                  child: PrimaryButton(
                    label: data.isPlaying ? 'Pause' : 'Reprendre',
                    icon: data.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    loading: data.isLoading && !data.isPlaying,
                    onPressed: () => data.isLive
                        ? controller.togglePlay()
                        : controller.open(book, startAt: data.position),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerButton extends StatelessWidget {
  const _TimerButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardSecondary,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.timer_outlined, size: 18, color: AppColors.lavender),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.sans(size: 12.5, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onTap, this.tooltip});
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: AppColors.cardSecondary,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 52,
            height: 52,
            child: Icon(icon, color: AppColors.lavender, size: 22),
          ),
        ),
      ),
    );
  }
}
