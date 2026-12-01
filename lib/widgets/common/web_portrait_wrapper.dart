import 'dart:math';
import 'package:material_ui/material_ui.dart';

/// A wrapper widget that constrains the web app to a mobile portrait aspect ratio (9:16)
/// on landscape displays.
class WebPortraitWrapper extends StatelessWidget {
  final Widget child;

  /// Standard portrait aspect ratio (9:16) for mobile layout simulation on web
  static const double portraitAspectRatio = 9.0 / 16.0;

  const WebPortraitWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final outerBackground = isDark
        ? theme.colorScheme.surfaceContainerLow
        : theme.colorScheme.primaryContainer.withValues(alpha: 0.3);

    return Container(
      color: outerBackground,
      child: Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final mediaQuery = MediaQuery.of(context);
            final isLandscape = constraints.maxWidth > constraints.maxHeight;

            // On landscape web displays, derive portrait width dynamically from viewport height using 9:16 ratio.
            // On portrait mobile web browsers, use 100% of available width.
            final double targetWidth = isLandscape
                ? min(constraints.maxWidth, constraints.maxHeight * portraitAspectRatio)
                : constraints.maxWidth;

            final double targetHeight = constraints.maxHeight;

            return Container(
              width: targetWidth,
              height: targetHeight,
              decoration: BoxDecoration(
                boxShadow: isLandscape
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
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
