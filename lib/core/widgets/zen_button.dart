import 'package:flutter/material.dart';
import '../theme/zen_design_tokens.dart';
import '../theme/zen_spacing.dart';
import '../utils/haptics.dart';
import '../utils/animations.dart';

enum ZenButtonVariant { primary, secondary, ghost }

class ZenButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final ZenButtonVariant variant;
  final IconData? icon;
  final bool isLoading;

  const ZenButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ZenButtonVariant.primary,
    this.icon,
    this.isLoading = false,
  });

  @override
  State<ZenButton> createState() => _ZenButtonState();
}

class _ZenButtonState extends State<ZenButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: ZenAnimations.tapFeedback,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.985).animate(
      CurvedAnimation(
        parent: _controller,
        curve: ZenAnimations.easeOutEditorial,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      setState(() => _isPressed = true);
      if (!ZenAnimations.shouldReduceMotion(context)) {
        _controller.forward();
      }
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      setState(() => _isPressed = false);
      _controller.reverse();
      ZenHaptics.light();
      widget.onPressed!();
    }
  }

  void _onTapCancel() {
    if (widget.onPressed != null) {
      setState(() => _isPressed = false);
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final bool isDisabled = widget.onPressed == null || widget.isLoading;

    Color bgColor;
    Color textColor;
    Border? border;

    switch (widget.variant) {
      case ZenButtonVariant.primary:
        bgColor = isDisabled ? tokens.surfaceVariant : tokens.bandBackground;
        textColor = isDisabled ? tokens.textTertiary : tokens.bandText;
        break;
      case ZenButtonVariant.secondary:
        bgColor = _isPressed ? tokens.surface : Colors.transparent;
        textColor = isDisabled ? tokens.textTertiary : tokens.textPrimary;
        border = Border.all(
          color: isDisabled
              ? tokens.border
              : (_isPressed ? tokens.primary : tokens.borderStrong),
          width: 1.0,
        );
        break;
      case ZenButtonVariant.ghost:
        bgColor = Colors.transparent;
        textColor = isDisabled ? tokens.textTertiary : tokens.primary;
        break;
    }

    final labelStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
          color: textColor,
          decoration: widget.variant == ZenButtonVariant.ghost
              ? TextDecoration.underline
              : null,
          decorationColor: widget.variant == ZenButtonVariant.ghost
              ? textColor.withOpacity(_isPressed ? 1.0 : 0.3)
              : null,
        );

    final buttonContent = AnimatedContainer(
      duration: ZenAnimations.tapFeedback,
      curve: ZenAnimations.easeOutEditorial,
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: ZenSpacing.xl),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: ZenRadii.fullRadius,
        border: border,
      ),
      child: Center(
        child: widget.isLoading
            ? _EditorialLoadingBar(color: textColor)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, color: textColor, size: 18),
                    const SizedBox(width: ZenSpacing.xs),
                  ],
                  Text(widget.label, style: labelStyle),
                ],
              ),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        ),
        child: buttonContent,
      ),
    );
  }
}

class _EditorialLoadingBar extends StatefulWidget {
  final Color color;
  const _EditorialLoadingBar({required this.color});

  @override
  State<_EditorialLoadingBar> createState() => _EditorialLoadingBarState();
}

class _EditorialLoadingBarState extends State<_EditorialLoadingBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.3, end: 1.0).animate(_controller),
      child: Container(
        width: 48,
        height: 2,
        color: widget.color,
      ),
    );
  }
}
