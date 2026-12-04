import 'package:material_ui/material_ui.dart';

import '../../config/ui_config.dart';

class GameNode extends StatefulWidget {
  final String title;
  final bool isLocked;
  final VoidCallback? onTap;
  final IconData icon;
  final Color color;

  const GameNode({
    super.key,
    required this.title,
    this.isLocked = false,
    this.onTap,
    this.icon = Icons.videogame_asset,
    this.color = Colors.amber,
  });

  @override
  State<GameNode> createState() => _GameNodeState();
}

class _GameNodeState extends State<GameNode> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.short,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.isLocked ? null : widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final float = widget.isLocked ? 0.0 : _controller.value * 8.0;
          return Transform.translate(
            offset: Offset(0, -float),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: AppSizes.gameNode,
                  height: AppSizes.gameNode,
                  decoration: BoxDecoration(
                    color: widget.isLocked ? AppColors.border : widget.color.withValues(alpha: AppOpacity.solid),
                    shape: BoxShape.circle,
                    boxShadow: [
                      if (!widget.isLocked)
                        BoxShadow(
                          color: widget.color.withValues(alpha: AppOpacity.muted),
                          blurRadius: 12 + (_controller.value * 4),
                          spreadRadius: 2 + (_controller.value * 2),
                        ),
                    ],
                    border: Border.all(
                      color: widget.isLocked ? AppColors.neutralMuted : widget.color,
                      width: AppSizes.borderThick,
                    ),
                  ),
                  child: Icon(
                    widget.isLocked ? Icons.lock : widget.icon,
                    color: widget.isLocked ? AppColors.neutralText : Colors.white,
                    size: AppIconSizes.lgPlus,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: AppOpacity.strong),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: AppFontSizes.xxs,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
