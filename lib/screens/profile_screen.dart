import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/reward_config.dart';
import '../config/ui_config.dart';
import '../config/ui_strings.dart';
import '../models/shop/shop_item.dart';
import '../providers/content_providers.dart';
import '../providers/progress_providers.dart';
import '../providers/shop_providers.dart';
import '../providers/navigation_providers.dart';
import 'avatar_customization_screen.dart';
import 'achievements_screen.dart';
import 'settings_screen.dart';
import 'streak_screen.dart';
import '../widgets/avatar/avatar_preview.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _openStreakScreen(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const StreakScreen()));
  }

  void _openShopScreen(WidgetRef ref) {
    ref.read(mainNavigationProvider.notifier).state = 1; // Switch to Shop tab
  }

  void _openSettingsScreen(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(progressProvider);
    final journeyAsync = ref.watch(journeyProvider);
    final catalogAsync = ref.watch(shopCatalogProvider);

    return progressAsync.when(
      data: (progress) => catalogAsync.when(
        data: (catalog) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    UIStrings.profileTitle,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  IconButton(
                    onPressed: () => _openSettingsScreen(context),
                    icon: const Icon(Icons.settings, size: 40),
                    tooltip: UIStrings.settingsTitle,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: _AvatarWithEditBadge(
                  equippedItemIds: progress.equippedItemIds,
                  catalog: catalog,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AvatarCustomizationScreen(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _NameField(currentName: progress.userName),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _openStreakScreen(context),
                      child: _StatCard(
                        icon: Icons.local_fire_department,
                        color: AppColors.streak,
                        label: 'Streak',
                        value: UIStrings.streakDays(progress.currentStreak),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _openShopScreen(ref),
                      child: _StatCard(
                        icon: RewardConfig.icon,
                        color: RewardConfig.color,
                        label:
                            RewardConfig.labelPlural[0].toUpperCase() +
                            RewardConfig.labelPlural.substring(1),
                        value: '${progress.totalPoints}',
                      ),
                    ),
                  ),
                ],
              ),
              journeyAsync.maybeWhen(
                data: (journey) {
                  final achievementCount = ref.read(progressServiceProvider).calculateAchievementCount(
                    journey: journey,
                    unlockedGameDifficulties: progress.unlockedGameDifficulties,
                  );

                  return Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.lg),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const AchievementsScreen(),
                              ),
                            ),
                            child: _StatCard(
                              icon: Icons.emoji_events,
                              color: AppColors.gold,
                              label: UIStrings.achievementsTitle,
                              value: '$achievementCount',
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                orElse: () => const SizedBox.shrink(),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                UIStrings.lessonsCompleted(progress.completedLessonIds.length),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading catalog: $e')),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error loading profile: $e')),
    );
  }
}

class _AvatarWithEditBadge extends StatelessWidget {
  final Map<String, String> equippedItemIds;
  final List<ShopItem> catalog;
  final VoidCallback onTap;

  const _AvatarWithEditBadge({
    required this.equippedItemIds,
    required this.catalog,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: Colors.grey.shade200,
            child: ClipOval(
              child: SizedBox(
                width: 96,
                height: 96,
                child: AvatarPreview(
                  equippedItemIds: equippedItemIds,
                  catalog: catalog,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -2,
            right: -2,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.edit, size: 16, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _NameField extends ConsumerStatefulWidget {
  final String? currentName;

  const _NameField({required this.currentName});

  @override
  ConsumerState<_NameField> createState() => _NameFieldState();
}

class _NameFieldState extends ConsumerState<_NameField> {
  bool _isEditing = false;
  late final TextEditingController _controller = TextEditingController(
    text: widget.currentName ?? '',
  );
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startEditing() {
    setState(() => _isEditing = true);
    FocusScope.of(context).requestFocus(_focusNode);
  }

  void _save() {
    final name = _controller.text.trim();
    if (name.isNotEmpty) {
      ref.read(progressProvider.notifier).updateUserName(name);
    } else {
      _controller.text = widget.currentName ?? '';
    }
    setState(() => _isEditing = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isEditing) {
      return TextField(
        controller: _controller,
        focusNode: _focusNode,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        maxLength: 20,
        decoration: const InputDecoration(
          labelText: UIStrings.yourNameLabel,
          border: OutlineInputBorder(),
          isDense: true,
          counterText: "",
        ),
        onSubmitted: (_) => _save(),
        onTapOutside: (_) => _save(),
      );
    }

    final hasName =
        widget.currentName != null && widget.currentName!.isNotEmpty;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Invisible placeholder to balance the edit icon on the right
        const Opacity(
          opacity: 0,
          child: Icon(Icons.edit, size: 18),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            hasName ? widget.currentName! : UIStrings.addNameHint,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: hasName ? null : Theme.of(context).colorScheme.outline,
                ),
          ),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: _startEditing,
          child: Icon(
            Icons.edit,
            size: 18,
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: AppSpacing.sm),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
