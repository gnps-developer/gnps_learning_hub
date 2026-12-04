import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/ui_config.dart';
import '../config/ui_strings.dart';

class AttributionsScreen extends StatelessWidget {
  const AttributionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(UIStrings.artworkAttributionsLabel),
      ),
      body: ListView(
        padding: AppInsets.card,
        children: const [
          _AttributionSection(
            title: UIStrings.attrCharacterAvatars,
            items: [
              _AttributionItem(
                name: UIStrings.attrBoyGirlAvatars,
                attribution: UIStrings.attrIndianVectors,
                url: UIStrings.attrVecteezyUrl,
              ),
            ],
          ),
          Divider(height: AppSpacing.xl),
          _AttributionSection(
            title: UIStrings.attrShopItems,
            items: [
              _AttributionItem(
                name: UIStrings.attrTurbans,
                attribution: UIStrings.attrIndianVectors,
                url: UIStrings.attrVecteezyUrl,
              ),
              _AttributionItem(
                name: UIStrings.attrAccessories,
                attribution: UIStrings.attrOriginalArtwork,
              ),
            ],
          ),
          Divider(height: AppSpacing.xl),
          _AttributionSection(
            title: UIStrings.attrAppIcons,
            items: [
              _AttributionItem(
                name: UIStrings.attrMaterialIcons,
                attribution: UIStrings.attrMaterialLicense,
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xl),
          Center(
            child: Text(
              UIStrings.attrThanks,
              style: TextStyle(
                fontStyle: FontStyle.italic,
                color: AppColors.neutral,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _AttributionSection extends StatelessWidget {
  final String title;
  final List<_AttributionItem> items;

  const _AttributionSection({
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
        const SizedBox(height: AppSpacing.ms),
        ...items,
      ],
    );
  }
}

class _AttributionItem extends StatelessWidget {
  final String name;
  final String attribution;
  final String? url;

  const _AttributionItem({
    required this.name,
    required this.attribution,
    this.url,
  });

  Future<void> _launchUrl() async {
    if (url == null) return;
    final uri = Uri.parse(url!);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLink = url != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          InkWell(
            onTap: isLink ? _launchUrl : null,
            child: Text(
              attribution,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isLink ? AppColors.info : null,
                    decoration: isLink ? TextDecoration.underline : null,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
