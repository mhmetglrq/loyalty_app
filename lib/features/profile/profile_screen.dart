import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/models/user.dart';
import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/core/widgets/empty_state.dart';
import 'package:loyalty_app/core/widgets/error_banner.dart';
import 'package:loyalty_app/core/widgets/points_balance_chip.dart';
import 'package:loyalty_app/core/widgets/skeleton_loader.dart';
import 'package:loyalty_app/core/widgets/tier_badge.dart';

import 'profile_notifier.dart';
import 'settings_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileNotifierProvider);
    final selectedTab = ref.watch(profileSurfaceTabProvider);

    return profileAsync.when(
      loading: () => const _ProfileLoadingView(),
      error: (error, _) => Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: ErrorBanner(
                title: 'Profile unavailable',
                message: error.toString(),
                actionLabel: 'Retry',
                onAction: () =>
                    ref.read(profileNotifierProvider.notifier).refresh(),
              ),
            ),
          ),
        ),
      ),
      data: (profile) {
        if (profile.isSignedOut) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: EmptyState(
                    icon: Icons.logout_rounded,
                    title: 'Signed out',
                    subtitle:
                        'Your cached profile has been cleared. Reload to restore the demo profile.',
                    cta: FilledButton(
                      onPressed: () =>
                          ref.read(profileNotifierProvider.notifier).refresh(),
                      child: const Text('Reload profile'),
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final content = CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      backgroundColor: AppColors.background,
                      foregroundColor: AppColors.secondary,
                      pinned: true,
                      elevation: 0,
                      title: Text(
                        'Profile',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      actions: [
                        IconButton(
                          tooltip: 'Settings',
                          onPressed: () => _openSettingsSheet(context),
                          icon: const Icon(Icons.settings_rounded),
                        ),
                      ],
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverToBoxAdapter(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 840),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: 16),
                              _ProfileHeaderCard(
                                user: profile.user,
                                onEditName: () =>
                                    _showEditNameDialog(context, ref),
                                onEditPhoto: () =>
                                    _showAvatarPicker(context, ref),
                                onSettings: () => _openSettingsSheet(context),
                              ),
                              const SizedBox(height: 16),
                              SegmentedButton<ProfileSurfaceTab>(
                                style: SegmentedButton.styleFrom(
                                  backgroundColor: AppColors.surface,
                                  selectedBackgroundColor:
                                      AppColors.primaryContainer,
                                  selectedForegroundColor: AppColors.onSurface,
                                  foregroundColor: AppColors.onBackground,
                                  side: const BorderSide(
                                    color: AppColors.outline,
                                    width: 1,
                                  ),
                                ),
                                segments: const [
                                  ButtonSegment<ProfileSurfaceTab>(
                                    value: ProfileSurfaceTab.overview,
                                    label: Text('Overview'),
                                    icon: Icon(Icons.person_rounded),
                                  ),
                                  ButtonSegment<ProfileSurfaceTab>(
                                    value: ProfileSurfaceTab.preferences,
                                    label: Text('Preferences'),
                                    icon: Icon(Icons.tune_rounded),
                                  ),
                                  ButtonSegment<ProfileSurfaceTab>(
                                    value: ProfileSurfaceTab.security,
                                    label: Text('Security'),
                                    icon: Icon(Icons.lock_rounded),
                                  ),
                                ],
                                selected: <ProfileSurfaceTab>{selectedTab},
                                onSelectionChanged: (selection) {
                                  ref
                                      .read(profileSurfaceTabProvider.notifier)
                                      .select(selection.first);
                                },
                              ),
                              const SizedBox(height: 16),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                child: switch (selectedTab) {
                                  ProfileSurfaceTab.overview =>
                                    _OverviewSection(profile: profile),
                                  ProfileSurfaceTab.preferences =>
                                    _PreferencesPreview(profile: profile),
                                  ProfileSurfaceTab.security =>
                                    _SecurityPreview(
                                      profile: profile,
                                      onSignOut: () async {
                                        final notifier = ref.read(
                                          profileNotifierProvider.notifier,
                                        );
                                        final loggedOut = await notifier
                                            .signOut();
                                        if (!context.mounted || !loggedOut) {
                                          return;
                                        }
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text('Signed out'),
                                          ),
                                        );
                                      },
                                    ),
                                },
                              ),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );

                if (constraints.maxWidth >= 840) {
                  return Center(child: SizedBox(width: 840, child: content));
                }

                return content;
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _showEditNameDialog(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(profileNotifierProvider.notifier);
    final currentName =
        ref.read(profileNotifierProvider).valueOrNull?.user.displayName ?? '';
    final controller = TextEditingController(text: currentName);

    final nextName = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Edit display name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Display name',
            hintText: 'Aylin Vault',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (!context.mounted || nextName == null) {
      return;
    }

    await notifier.updateDisplayName(nextName);
  }

  Future<void> _showAvatarPicker(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(profileNotifierProvider.notifier);
    final currentPhotoPath = ref
        .read(profileNotifierProvider)
        .valueOrNull
        ?.user
        .photoPath;
    final selected = await showDialog<String?>(
      context: context,
      builder: (_) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Choose profile crest'),
          content: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _avatarOptions
                .map(
                  (option) => ChoiceChip(
                    label: Text(option.label),
                    selected: currentPhotoPath == option.value,
                    onSelected: (_) => Navigator.of(context).pop(option.value),
                  ),
                )
                .toList(growable: false),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
            TextButton(
              onPressed: currentPhotoPath == null
                  ? null
                  : () => Navigator.of(context).pop(''),
              child: const Text('Clear'),
            ),
          ],
        );
      },
    );

    if (!context.mounted || selected == null) {
      return;
    }

    if (selected.isEmpty) {
      await notifier.clearPhotoPath();
      return;
    }

    await notifier.updatePhotoPath(selected);
  }

  Future<void> _openSettingsSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      useSafeArea: true,
      builder: (_) {
        return const FractionallySizedBox(
          heightFactor: 0.94,
          child: SettingsScreen(),
        );
      },
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({
    required this.user,
    required this.onEditName,
    required this.onEditPhoto,
    required this.onSettings,
  });

  final User user;
  final VoidCallback onEditName;
  final VoidCallback onEditPhoto;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.outline, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: 'profile-avatar',
                  child: _ProfileAvatar(photoPath: user.photoPath),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.displayName,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        user.primaryIdentifier,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.onBackground,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TierBadge(
                        tier: user.tier,
                        label: user.tier.name.toUpperCase(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            PointsBalanceChip(points: user.balance, label: 'points'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: onEditName,
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  label: const Text('Edit name'),
                ),
                OutlinedButton.icon(
                  onPressed: onEditPhoto,
                  icon: const Icon(Icons.badge_rounded, size: 18),
                  label: const Text('Change crest'),
                ),
                FilledButton.tonalIcon(
                  onPressed: onSettings,
                  icon: const Icon(Icons.settings_rounded, size: 18),
                  label: const Text('Open settings'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.photoPath});

  final String? photoPath;

  @override
  Widget build(BuildContext context) {
    final option = _avatarOptions.firstWhere(
      (entry) => entry.value == photoPath,
      orElse: () => _avatarOptions.first,
    );

    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: AppColors.secondary, width: 1.5),
      ),
      child: Center(
        child: Icon(option.icon, color: AppColors.secondary, size: 36),
      ),
    );
  }
}

class _OverviewSection extends StatelessWidget {
  const _OverviewSection({required this.profile});

  final ProfileState profile;

  @override
  Widget build(BuildContext context) {
    final user = profile.user;
    return Column(
      key: const ValueKey<String>('overview'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionCard(
          title: 'Membership snapshot',
          icon: Icons.workspace_premium_rounded,
          child: Column(
            children: [
              _MetricRow(label: 'Points balance', value: '${user.balance}'),
              const SizedBox(height: 12),
              _MetricRow(
                label: 'Lifetime earned',
                value: '${user.pointsAccount.lifetimeEarned}',
              ),
              const SizedBox(height: 12),
              _MetricRow(
                label: 'Lifetime redeemed',
                value: '${user.pointsAccount.lifetimeRedeemed}',
              ),
              const SizedBox(height: 12),
              _MetricRow(label: 'Joined', value: _formatDate(user.createdAt)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Linked wallets',
          icon: Icons.account_balance_wallet_rounded,
          child: profile.linkedAccountCount == 0
              ? EmptyState(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'No linked accounts',
                  subtitle:
                      'Add a wallet or account in settings to speed up redemptions.',
                  cta: OutlinedButton(
                    onPressed: () {},
                    child: const Text('Open settings'),
                  ),
                )
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: user.linkedAccounts
                      .map(
                        (account) =>
                            _RemovableChip(label: account, onRemoved: () {}),
                      )
                      .toList(growable: false),
                ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Payment cards',
          icon: Icons.credit_card_rounded,
          child: profile.linkedCardCount == 0
              ? EmptyState(
                  icon: Icons.credit_card_off_rounded,
                  title: 'No linked cards',
                  subtitle:
                      'Link a card in settings to unlock quick profile actions.',
                  cta: OutlinedButton(
                    onPressed: () {},
                    child: const Text('Open settings'),
                  ),
                )
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: user.linkedCards
                      .map(
                        (card) => _RemovableChip(label: card, onRemoved: () {}),
                      )
                      .toList(growable: false),
                ),
        ),
      ],
    );
  }
}

class _PreferencesPreview extends StatelessWidget {
  const _PreferencesPreview({required this.profile});

  final ProfileState profile;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey<String>('preferences'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionCard(
          title: 'Notifications',
          icon: Icons.notifications_active_rounded,
          child: Text(
            profile.notificationsEnabled
                ? 'Notifications are enabled for reward, campaign, and tier updates.'
                : 'Notifications are disabled. You will not receive loyalty updates.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.onBackground),
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Language',
          icon: Icons.language_rounded,
          child: Text(
            profile.languageCode == 'tr' ? 'Türkçe' : 'English',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Theme',
          icon: Icons.dark_mode_rounded,
          child: Text(
            profile.darkModeEnabled ? 'Dark mode active' : 'Light mode active',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _SecurityPreview extends StatelessWidget {
  const _SecurityPreview({required this.profile, required this.onSignOut});

  final ProfileState profile;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      key: const ValueKey<String>('security'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionCard(
          title: 'Account security',
          icon: Icons.shield_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Session identity',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                profile.user.email,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.onBackground,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onSignOut,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  minimumSize: const Size.fromHeight(52),
                ),
                child: const Text('Log out'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.outline, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.onBackground,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _RemovableChip extends StatelessWidget {
  const _RemovableChip({required this.label, required this.onRemoved});

  final String label;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context) {
    return Chip(
      backgroundColor: AppColors.secondaryContainer,
      side: const BorderSide(color: AppColors.secondary, width: 1),
      label: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(color: AppColors.onSurface),
      ),
      deleteIcon: const Icon(
        Icons.close_rounded,
        color: AppColors.secondary,
        size: 18,
      ),
      onDeleted: onRemoved,
    );
  }
}

class _ProfileLoadingView extends StatelessWidget {
  const _ProfileLoadingView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: const [
            SkeletonCard(height: 160, borderRadius: 10),
            SizedBox(height: 16),
            SkeletonCard(height: 56, borderRadius: 10),
            SizedBox(height: 16),
            SkeletonCard(height: 220, borderRadius: 10),
            SizedBox(height: 16),
            SkeletonCard(height: 220, borderRadius: 10),
          ],
        ),
      ),
    );
  }
}

class _AvatarOption {
  const _AvatarOption({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;
}

const List<_AvatarOption> _avatarOptions = <_AvatarOption>[
  _AvatarOption(
    value: 'crest',
    label: 'Crest',
    icon: Icons.workspace_premium_rounded,
  ),
  _AvatarOption(value: 'helm', label: 'Helm', icon: Icons.shield_rounded),
  _AvatarOption(value: 'ruby', label: 'Ruby', icon: Icons.diamond_rounded),
];

String _formatDate(DateTime dateTime) {
  const months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final month = months[dateTime.month - 1];
  return '$month ${dateTime.day}, ${dateTime.year}';
}
