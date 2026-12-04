import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../config/app_routes.dart';
import '../config/ui_config.dart';
import '../config/ui_strings.dart';
import '../models/avatar/avatar_slot.dart';
import '../providers/progress_providers.dart';
import '../providers/shop_providers.dart';

class AvatarSelectionScreen extends ConsumerStatefulWidget {
  const AvatarSelectionScreen({super.key});

  @override
  ConsumerState<AvatarSelectionScreen> createState() =>
      _AvatarSelectionScreenState();
}

class _AvatarSelectionScreenState extends ConsumerState<AvatarSelectionScreen> {
  String? _selectedId;
  bool _saving = false;
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _canContinue =>
      _selectedId != null && _nameController.text.trim().isNotEmpty && !_saving;

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(shopCatalogProvider);

    return catalogAsync.when(
      data: (catalog) {
        final baseAvatars =
            catalog.where((i) => i.avatarSlot == AvatarSlot.base).toList();
        final typedName = _nameController.text.trim();

        return Scaffold(
          appBar: AppBar(title: const Text(UIStrings.chooseAvatarTitle)),
          body: SafeArea(
            child: Padding(
              padding: AppInsets.screen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    UIStrings.callYouPrompt,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.ms),
                  TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    maxLength: 20,
                    decoration: const InputDecoration(
                      hintText: UIStrings.yourNameLabel,
                      border: OutlineInputBorder(),
                      counterText: "",
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    UIStrings.pickAvatarPrompt,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      children: baseAvatars.map((avatar) {
                        final selected = _selectedId == avatar.id;
                        return InkWell(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          onTap: () => setState(() => _selectedId = avatar.id),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              border: Border.all(
                                color: selected
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).colorScheme.outlineVariant,
                                width: selected ? 3 : 1,
                              ),
                            ),
                            padding: AppInsets.card,
                            child: avatar.imageAssetPath != null
                                ? SvgPicture.asset(
                                    avatar.imageAssetPath!,
                                    fit: BoxFit.contain,
                                  )
                                : Icon(avatar.icon, size: AppIconSizes.display, color: avatar.color),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: !_canContinue
                        ? null
                        : () async {
                            setState(() => _saving = true);
                            final avatar = baseAvatars.firstWhere(
                              (a) => a.id == _selectedId,
                            );
                            final notifier = ref.read(progressProvider.notifier);
                            await notifier.updateUserName(typedName);
                            await notifier.equipItem(avatar);
                            await notifier.completeOnboarding();
                            if (context.mounted) {
                              context.go(AppRoutes.journey);
                            }
                          },
                    child: _saving
                        ? const SizedBox(
                            height: AppIconSizes.md,
                            width: AppIconSizes.md,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Padding(
                            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                            child: Text(UIStrings.continueLabel),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text(UIStrings.errorLoadingAvatars(e))),
      ),
    );
  }
}
