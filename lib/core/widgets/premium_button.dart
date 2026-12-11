import 'package:flutter/material.dart';
import 'package:library_app/core/theme/app_colors.dart';

/// الزر الأساسي: زوايا ناعمة، تدرّج، ظل، وبينضغط شوي تحت الإصبع.
class PremiumButton extends StatefulWidget {
  const PremiumButton({
    super.key,
    required this.text,
    required this.onTap,
    this.icon,
    this.outlined = false,
  });

  final String text;
  final VoidCallback onTap;
  final IconData? icon;

  /// الزر الثانوي: شفاف بإطار أبيض (فوق صورة).
  final bool outlined;

  @override
  State<PremiumButton> createState() => _PremiumButtonState();
}

class _PremiumButtonState extends State<PremiumButton> {
  bool _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: Container(
            height: 54,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: widget.outlined ? AppColors.glassFaint : null,
              gradient: widget.outlined
                  ? null
                  : const LinearGradient(
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                      colors: [AppColors.mid, AppColors.dark],
                    ),
              shape: RoundedSuperellipseBorder(
                borderRadius: BorderRadius.circular(20),
                side: widget.outlined
                    ? const BorderSide(color: AppColors.glassBorder, width: 1.5)
                    : BorderSide.none,
              ),
              shadows: widget.outlined
                  ? null
                  : const [
                      BoxShadow(
                        color: AppColors.buttonShadow,
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, color: Colors.white, size: 22),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    widget.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
