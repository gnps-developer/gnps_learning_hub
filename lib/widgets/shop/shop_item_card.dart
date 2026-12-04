import 'package:material_ui/material_ui.dart';
import '../../config/reward_config.dart';
import '../../config/ui_config.dart';
import '../../config/ui_strings.dart';
import '../../models/shop/shop_item.dart';

import 'shop_item_display.dart';

class ShopItemCard extends StatelessWidget {
  final ShopItem item;
  final bool owned;
  final int quantity;
  final bool canAfford;
  final VoidCallback onBuy;

  const ShopItemCard({
    super.key,
    required this.item,
    required this.owned,
    required this.quantity,
    required this.canAfford,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    final isSoldOut = owned && !item.stackable;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.ms),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShopItemDisplay(item: item),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        item.name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(
                          context,
                        ).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: AppFontSizes.smPlus,
                            ),
                      ),
                      Text(
                        item.description,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(
                              color: AppColors.neutralText,
                              fontSize: AppFontSizes.xs,
                            ),
                      ),
                    ],
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (item.stackable && quantity > 0)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                          child: Text(
                            UIStrings.ownedCount(quantity),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.successDark,
                                  fontWeight: FontWeight.w600,
                                  fontSize: AppFontSizes.xs,
                                ),
                          ),
                        ),
                      SizedBox(
                        width: double.infinity,
                        height: AppSizes.buttonSmallHeight,
                        child: isSoldOut
                            ? const OutlinedButton(
                                onPressed: null,
                                child: Text(
                                  UIStrings.ownedLabel,
                                  style: TextStyle(fontSize: AppFontSizes.sm),
                                ),
                              )
                            : ElevatedButton(
                                onPressed: canAfford ? onBuy : null,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                                  visualDensity: VisualDensity.compact,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(RewardConfig.icon, size: AppIconSizes.xs),
                                    const SizedBox(width: AppSpacing.xxs),
                                    Text(
                                      '${item.price}',
                                      style: const TextStyle(fontSize: AppFontSizes.sm),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
