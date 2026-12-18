import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../data/providers/auth_providers.dart';

class AppTopBar extends ConsumerWidget implements PreferredSizeWidget {
  const AppTopBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final authUser = ref.watch(authStateProvider).valueOrNull;
    final photo = profile?.photoUrl;
    final name = (profile?.name.isNotEmpty ?? false) ? profile!.name : (authUser?.displayName ?? '');

    return AppBar(
      toolbarHeight: 60,
      backgroundColor: AppColors.appBar,
      leading: Builder(
        builder: (ctx) => IconButton(
          tooltip: 'Menu',
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => Scaffold.of(ctx).openDrawer(),
        ),
      ),
      title: const AppLogo(),
      actions: [
        IconButton(
          tooltip: 'Rechercher',
          icon: const Icon(Icons.search_rounded),
          onPressed: () => context.pushNamed(AppRoutes.search),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12, left: 4),
          child: GestureDetector(
            onTap: () => context.pushNamed(AppRoutes.profile),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.cardPrimary,
              backgroundImage: photo != null ? CachedNetworkImageProvider(photo) : null,
              child: photo == null
                  ? Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: AppTypography.sans(size: 13, weight: FontWeight.w800, color: AppColors.lavender),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}
