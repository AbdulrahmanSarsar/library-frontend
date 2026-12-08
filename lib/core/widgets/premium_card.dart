import 'package:flutter/material.dart';
import 'package:library_app/core/theme/app_colors.dart';

class PremiumCard extends StatefulWidget {
  const PremiumCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.radius = 26,
    this.width,
    this.color = Colors.white,
    this.side = BorderSide.none,
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double? width;
  final Color color;
  final BorderSide side;

  @override
  State<PremiumCard> createState() => _PremiumCardState();
}

class _PremiumCardState extends State<PremiumCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 110),
        child: Container(
          width: widget.width,
          padding: widget.padding,
          clipBehavior: Clip.antiAlias,
          decoration: ShapeDecoration(
            color: widget.color,
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(widget.radius),
              side: widget.side,
            ),
            shadows: const [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
              BoxShadow(
                color: AppColors.shadowSoft,
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
