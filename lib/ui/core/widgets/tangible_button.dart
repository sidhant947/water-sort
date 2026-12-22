import 'package:material_ui/material_ui.dart';

class TangibleButton extends StatefulWidget {
  const TangibleButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isSecondary = false,
    this.height = 56,
    this.icon,
    this.color,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isSecondary;
  final double height;
  final IconData? icon;
  final Color? color;

  @override
  State<TangibleButton> createState() => _TangibleButtonState();
}

class _TangibleButtonState extends State<TangibleButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isInteractive = widget.onPressed != null;
    final accent = widget.color ?? scheme.primary;

    final Color bgColor;
    final Color fgColor;
    if (!isInteractive) {
      bgColor = scheme.surfaceContainerHighest.withValues(alpha: 0.45);
      fgColor = scheme.onSurface.withValues(alpha: 0.38);
    } else if (widget.isSecondary) {
      bgColor = _isPressed
          ? scheme.surfaceContainerHighest
          : (_isHovered
              ? scheme.surfaceContainerHigh
              : scheme.surfaceContainer);
      fgColor = widget.color ?? scheme.onSurface;
    } else {
      bgColor = _isPressed
          ? Color.lerp(accent, Colors.white, 0.14)!
          : accent;
      fgColor = accent.computeLuminance() > 0.45 ? Colors.black : Colors.white;
    }

    final double radius = _isPressed
        ? 14
        : (_isHovered ? 20 : widget.height / 2);

    return MouseRegion(
      cursor: isInteractive ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) {
        if (isInteractive) setState(() => _isHovered = true);
      },
      onExit: (_) {
        if (isInteractive) setState(() => _isHovered = false);
      },
      child: GestureDetector(
        onTapDown: (_) {
          if (isInteractive) setState(() => _isPressed = true);
        },
        onTapUp: (_) {
          if (isInteractive) {
            setState(() => _isPressed = false);
            widget.onPressed?.call();
          }
        },
        onTapCancel: () {
          if (isInteractive) setState(() => _isPressed = false);
        },
        child: AnimatedScale(
          scale: _isPressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            height: widget.height,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(radius),
              border: widget.isSecondary
                  ? Border.all(
                      color: widget.color?.withValues(alpha: 0.45) ??
                          scheme.outlineVariant,
                      width: 1,
                    )
                  : null,
              boxShadow: !widget.isSecondary && isInteractive
                  ? [
                      BoxShadow(
                        color: accent.withValues(alpha: _isPressed ? 0.18 : 0.28),
                        blurRadius: _isPressed ? 8 : 16,
                        offset: Offset(0, _isPressed ? 2 : 6),
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 20, color: fgColor),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    widget.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      color: fgColor,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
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
