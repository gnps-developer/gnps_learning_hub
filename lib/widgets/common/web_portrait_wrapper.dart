import 'dart:math';
import 'package:material_ui/material_ui.dart';

import '../../config/ui_config.dart';

/// A wrapper widget that constrains the web app to a spacious tablet portrait aspect ratio (3:4)
/// on landscape displays.
class WebPortraitWrapper extends StatelessWidget {
  final Widget child;

  /// Default portrait aspect ratio (3:4) for a wider tablet layout simulation on web
  final double aspectRatio;

  const WebPortraitWrapper({
    super.key,
    required this.child,
    this.aspectRatio = 3.0 / 4.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final outerBackground = isDark
        ? theme.colorScheme.surfaceContainerLow
        : theme.colorScheme.primaryContainer.withValues(alpha: AppOpacity.disabled);

    return Container(
      color: outerBackground,
      child: Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final mediaQuery = MediaQuery.of(context);
            final isLandscape = constraints.maxWidth > constraints.maxHeight;

            // On landscape web displays, derive width dynamically from viewport height using the 3:4 aspect ratio.
            // On portrait mobile web browsers, use 100% of available width.
            final double targetWidth = isLandscape
                ? min(constraints.maxWidth, constraints.maxHeight * aspectRatio)
                : constraints.maxWidth;

            final double targetHeight = constraints.maxHeight;

            return Container(
              width: targetWidth,
              height: targetHeight,
              decoration: BoxDecoration(
                boxShadow: isLandscape
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: AppOpacity.subtle),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ]
                    : null,
              ),
              child: ClipRect(
                child: MediaQuery(
                  data: mediaQuery.copyWith(
                    size: Size(targetWidth, targetHeight),
                  ),
                  child: child,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
