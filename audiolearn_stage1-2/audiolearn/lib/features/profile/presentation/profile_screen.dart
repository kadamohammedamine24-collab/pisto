import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../data/providers/auth_providers.dart';
import '../../../data/repositories/auth_repository.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final authUser = ref.watch(authStateProvider).valueOrNull;
    final name = (profile?.name.isNotEmpty ?? false) ? profile!.name : (authUser?.displayName ?? '');
    final email = profile?.email ?? authUser?.email ?? '';
    final photo = profile?.photoUrl;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: AppColors.cardPrimary,
              backgroundImage: photo != null ? CachedNetworkImageProvider(photo) : null,
              child: photo == null
                  ? Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: AppTypography.sans(size: 32, weight: FontWeight.w800, color: AppColors.lavender),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          Text(name, textAlign: TextAlign.center, style: AppTypography.pageTitle()),
          const SizedBox(height: 4),
          Text(email, textAlign: TextAlign.center, style: AppTypography.body()),
          const SizedBox(height: 32),
          PrimaryButton(
            label: 'Se déconnecter',
            icon: Icons.logout_rounded,
            onPressed: () async {
              Navigator.of(context).maybePop();
              await ref.read(authRepositoryProvider).signOut();
            },
          ),
        ],
      ),
    );
  }
}
