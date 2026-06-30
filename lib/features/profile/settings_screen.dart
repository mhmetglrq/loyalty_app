import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyalty_app/core/theme/app_colors.dart';
import 'package:loyalty_app/core/widgets/empty_state.dart';
import 'package:loyalty_app/core/widgets/error_banner.dart';
import 'package:loyalty_app/core/widgets/skeleton_loader.dart';
import 'package:loyalty_app/core/widgets/tier_badge.dart';

import 'profile_notifier.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileNotifierProvider);

    return profileAsync.when(
      loading: () => const _SettingsLoadingView(),
      error: (error, _) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.secondary,
          title: const Text('Settings'),
          leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: ErrorBanner(
                title: 'Settings unavailable',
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
            appBar: AppBar(
              backgroundColor: AppColors.background,
              foregroundColor: AppColors.secondary,
              title: const Text('Settings'),
              leading: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: EmptyState(
                    icon: Icons.logout_rounded,
                    title: 'Signed out',
                    subtitle:
                        'Your profile cache was cleared. Reopen the profile screen to start again.',
                    cta: OutlinedButton(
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
          appBar: AppBar(
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.secondary,
            title: const Text('Settings'),
            leading: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final content = ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 840),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _SettingsHeader(profile: profile),
                          const SizedBox(height: 16),
                          _SettingsSectionCard(
                            title: 'Profile',
                            icon: Icons.person_rounded,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    _ProfileMiniAvatar(
                                      photoPath: profile.user.photoPath,
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            profile.user.displayName,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                                  color: AppColors.onSurface,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            profile.user.primaryIdentifier,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: AppColors.onBackground,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    FilledButton.tonalIcon(
                                      onPressed: () =>
                                          _showEditNameDialog(context, ref),
                                      icon: const Icon(
                                        Icons.edit_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Edit name'),
                                    ),
                                    OutlinedButton.icon(
                                      onPressed: () =>
                                          _showAvatarPicker(context, ref),
                                      icon: const Icon(
                                        Icons.badge_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Change crest'),
                                    ),
                                    OutlinedButton.icon(
                                      onPressed: () =>
                                          _showAddCardDialog(context, ref),
                                      icon: const Icon(
                                        Icons.credit_card_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Add card'),
                                    ),
                                    OutlinedButton.icon(
                                      onPressed: () =>
                                          _showAddAccountDialog(context, ref),
                                      icon: const Icon(
                                        Icons.account_balance_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Add account'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          _SettingsSectionCard(
                            title: 'Preferences',
                            icon: Icons.tune_rounded,
                            child: Column(
                              children: [
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  value: profile.notificationsEnabled,
                                  onChanged: (value) {
                                    ref
                                        .read(profileNotifierProvider.notifier)
                                        .setNotificationsEnabled(value);
                                  },
                                  activeThumbColor: AppColors.secondary,
                                  title: const Text('Notifications'),
                                  subtitle: const Text(
                                    'Reward alerts, campaign updates, and tier notices.',
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _ChoiceRow(
                                  title: 'Language',
                                  value: profile.languageCode == 'tr'
                                      ? 'Türkçe'
                                      : 'English',
                                  onPrimary: () {
                                    ref
                                        .read(profileNotifierProvider.notifier)
                                        .setLanguageCode('en');
                                  },
                                  onSecondary: () {
                                    ref
                                        .read(profileNotifierProvider.notifier)
                                        .setLanguageCode('tr');
                                  },
                                  primaryLabel: 'EN',
                                  secondaryLabel: 'TR',
                                ),
                                const SizedBox(height: 16),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  value: profile.darkModeEnabled,
                                  onChanged: (value) {
                                    ref
                                        .read(profileNotifierProvider.notifier)
                                        .setDarkModeEnabled(value);
                                  },
                                  activeThumbColor: AppColors.secondary,
                                  title: const Text('Dark mode'),
                                  subtitle: Text(
                                    profile.darkModeEnabled
                                        ? 'Dark fantasy theme active'
                                        : 'Light mode active',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          _SettingsSectionCard(
                            title: 'Linked cards',
                            icon: Icons.credit_card_rounded,
                            child: profile.linkedCardCount == 0
                                ? EmptyState(
                                    icon: Icons.credit_card_off_rounded,
                                    title: 'No linked cards',
                                    subtitle:
                                        'Add a payment card to streamline checkouts and redemptions.',
                                    cta: OutlinedButton(
                                      onPressed: () =>
                                          _showAddCardDialog(context, ref),
                                      child: const Text('Add card'),
                                    ),
                                  )
                                : Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: profile.user.linkedCards
                                        .map(
                                          (card) => InputChip(
                                            backgroundColor:
                                                AppColors.secondaryContainer,
                                            label: Text(card),
                                            labelStyle: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
                                                  color: AppColors.onSurface,
                                                ),
                                            deleteIcon: const Icon(
                                              Icons.close_rounded,
                                              size: 18,
                                              color: AppColors.secondary,
                                            ),
                                            onDeleted: () {
                                              ref
                                                  .read(
                                                    profileNotifierProvider
                                                        .notifier,
                                                  )
                                                  .removeLinkedCard(card);
                                            },
                                          ),
                                        )
                                        .toList(growable: false),
                                  ),
                          ),
                          const SizedBox(height: 16),
                          _SettingsSectionCard(
                            title: 'Linked accounts',
                            icon: Icons.account_balance_wallet_rounded,
                            child: profile.linkedAccountCount == 0
                                ? EmptyState(
                                    icon: Icons.account_balance_wallet_outlined,
                                    title: 'No linked accounts',
                                    subtitle:
                                        'Connect a wallet or account to expand payment options.',
                                    cta: OutlinedButton(
                                      onPressed: () =>
                                          _showAddAccountDialog(context, ref),
                                      child: const Text('Add account'),
                                    ),
                                  )
                                : Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: profile.user.linkedAccounts
                                        .map(
                                          (account) => InputChip(
                                            backgroundColor:
                                                AppColors.primaryContainer,
                                            label: Text(account),
                                            labelStyle: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
                                                  color: AppColors.onSurface,
                                                ),
                                            deleteIcon: const Icon(
                                              Icons.close_rounded,
                                              size: 18,
                                              color: AppColors.secondary,
                                            ),
                                            onDeleted: () {
                                              ref
                                                  .read(
                                                    profileNotifierProvider
                                                        .notifier,
                                                  )
                                                  .removeLinkedAccount(account);
                                            },
                                          ),
                                        )
                                        .toList(growable: false),
                                  ),
                          ),
                          const SizedBox(height: 16),
                          _SettingsSectionCard(
                            title: 'Tier summary',
                            icon: Icons.workspace_premium_rounded,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TierBadge(
                                  tier: profile.user.tier,
                                  label: profile.user.tier.name.toUpperCase(),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Tier benefits and rewards update automatically with your balance.',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: AppColors.onBackground),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          _SettingsSectionCard(
                            title: 'Session',
                            icon: Icons.logout_rounded,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Signing out clears the cached profile state and returns you to the login flow.',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: AppColors.onBackground),
                                ),
                                const SizedBox(height: 16),
                                FilledButton(
                                  onPressed: profile.isBusy
                                      ? null
                                      : () async {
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
                          const SizedBox(height: 24),
                        ],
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
          decoration: const InputDecoration(labelText: 'Display name'),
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

  Future<void> _showAddCardDialog(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(profileNotifierProvider.notifier);
    final controller = TextEditingController();
    final nextValue = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Add linked card'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Card label',
            hintText: 'Visa •••• 1284',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (!context.mounted || nextValue == null) {
      return;
    }

    await notifier.addLinkedCard(nextValue);
  }

  Future<void> _showAddAccountDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final notifier = ref.read(profileNotifierProvider.notifier);
    final controller = TextEditingController();
    final nextValue = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Add linked account'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Account label',
            hintText: 'Apple Pay',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (!context.mounted || nextValue == null) {
      return;
    }

    await notifier.addLinkedAccount(nextValue);
  }
}

class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader({required this.profile});

  final ProfileState profile;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.outline, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Hero(
              tag: 'profile-avatar',
              child: _ProfileMiniAvatar(photoPath: profile.user.photoPath),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.user.displayName,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    profile.user.primaryIdentifier,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.onBackground,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TierBadge(
                    tier: profile.user.tier,
                    label: profile.user.tier.name.toUpperCase(),
                    compact: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSectionCard extends StatelessWidget {
  const _SettingsSectionCard({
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

class _ProfileMiniAvatar extends StatelessWidget {
  const _ProfileMiniAvatar({required this.photoPath});

  final String? photoPath;

  @override
  Widget build(BuildContext context) {
    final option = _avatarOptions.firstWhere(
      (entry) => entry.value == photoPath,
      orElse: () => _avatarOptions.first,
    );

    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: AppColors.secondary, width: 1.5),
      ),
      child: Center(
        child: Icon(option.icon, color: AppColors.secondary, size: 28),
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.title,
    required this.value,
    required this.onPrimary,
    required this.onSecondary,
    required this.primaryLabel,
    required this.secondaryLabel,
  });

  final String title;
  final String value;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;
  final String primaryLabel;
  final String secondaryLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.onSurface),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: onPrimary,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                    color: AppColors.secondary,
                    width: 1.5,
                  ),
                  foregroundColor: AppColors.secondary,
                ),
                child: Text(primaryLabel),
              ),
              OutlinedButton(
                onPressed: onSecondary,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                    color: AppColors.secondary,
                    width: 1.5,
                  ),
                  foregroundColor: AppColors.secondary,
                ),
                child: Text(secondaryLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsLoadingView extends StatelessWidget {
  const _SettingsLoadingView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.secondary,
        title: const Text('Settings'),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: const [
            SkeletonCard(height: 140, borderRadius: 10),
            SizedBox(height: 16),
            SkeletonCard(height: 210, borderRadius: 10),
            SizedBox(height: 16),
            SkeletonCard(height: 240, borderRadius: 10),
            SizedBox(height: 16),
            SkeletonCard(height: 180, borderRadius: 10),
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
