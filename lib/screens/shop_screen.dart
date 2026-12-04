import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/reward_config.dart';
import '../config/ui_config.dart';
import '../config/ui_strings.dart';
import '../models/progress.dart';
import '../models/avatar/avatar_slot.dart';
import '../models/shop/shop_item.dart';
import '../models/shop/shop_item_category.dart';
import '../providers/progress_providers.dart';
import '../providers/shop_providers.dart';
import '../services/progress_service.dart';
import '../widgets/shop/gem_balance.dart';
import '../widgets/shop/shop_item_card.dart';

class ShopScreen extends ConsumerWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(progressProvider);

    return progressAsync.when(
      data: (progress) => _ShopContent(progress: progress),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => const Center(child: Text(UIStrings.shopLoadError)),
    );
  }
}

class _ShopContent extends ConsumerStatefulWidget {
  final LocalProgress progress;

  const _ShopContent({required this.progress});

  @override
  ConsumerState<_ShopContent> createState() => _ShopContentState();
}

class _ShopContentState extends ConsumerState<_ShopContent> {
  String _selectedFilter = UIStrings.shopFilterAll;

  Future<void> _buy(BuildContext context, ShopItem item) async {
    final result = await ref.read(progressProvider.notifier).purchaseItem(item);
    if (!context.mounted) return;

    final message = switch (result) {
      PurchaseResult.success => UIStrings.purchaseSuccess(item.name),
      PurchaseResult.insufficientGems =>
        UIStrings.purchaseInsufficient(RewardConfig.labelPlural),
      PurchaseResult.alreadyOwned => UIStrings.purchaseAlreadyOwned(item.name),
    };

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final service = ref.read(progressServiceProvider);
    final catalogAsync = ref.watch(shopCatalogProvider);

    return catalogAsync.when(
      data: (catalog) {
        final currentBaseId = widget.progress.equippedItemIds[AvatarSlot.base.name];

        final purchasableCatalog = catalog.where((i) {
          final isPurchasable = i.price > 0;
          final isCompatible = i.supportedAvatarIds == null ||
              (currentBaseId != null &&
                  i.supportedAvatarIds!.contains(currentBaseId));
          return isPurchasable && isCompatible;
        }).toList();

        // Determine available filters based on content
        final List<String> filters = [UIStrings.shopFilterAll];
        if (purchasableCatalog.any((i) => i.category == ShopItemCategory.powerUp)) {
          filters.add(UIStrings.shopFilterPowerUps);
        }
        for (final slot in AvatarSlot.values) {
          if (slot == AvatarSlot.base || slot == AvatarSlot.skinTone) continue;
          if (purchasableCatalog.any((i) => i.avatarSlot == slot)) {
            filters.add(slot.displayName);
          }
        }

        final filteredItems = purchasableCatalog.where((i) {
          if (_selectedFilter == UIStrings.shopFilterAll) return true;
          if (_selectedFilter == UIStrings.shopFilterPowerUps) {
            return i.category == ShopItemCategory.powerUp;
          }
          return i.avatarSlot?.displayName == _selectedFilter;
        }).toList();

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        UIStrings.shopTitle,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      GemBalance(points: widget.progress.totalPoints),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: AppSizes.chipBarHeight,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    itemCount: filters.length,
                    itemBuilder: (context, index) {
                      final filter = filters[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: ChoiceChip(
                          label: Text(filter),
                          selected: _selectedFilter == filter,
                          onSelected: (selected) {
                            if (selected) setState(() => _selectedFilter = filter);
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: filteredItems.isEmpty
                      ? const Center(child: Text(UIStrings.noShopItems))
                      : GridView.builder(
                          padding: AppInsets.card,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.68,
                          ),
                          itemCount: filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = filteredItems[index];
                            return ShopItemCard(
                              item: item,
                              owned: service.isItemOwned(widget.progress, item.id),
                              quantity: service.itemQuantity(widget.progress, item.id),
                              canAfford: widget.progress.totalPoints >= item.price,
                              onBuy: () => _buy(context, item),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) =>
          Center(child: Text(UIStrings.errorLoadingCatalog(e))),
    );
  }
}
