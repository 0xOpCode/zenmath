import 'package:flutter/material.dart';
import '../theme/zen_design_tokens.dart';
import '../theme/zen_spacing.dart';
import '../theme/zen_typography.dart';
import '../utils/animations.dart';
import '../utils/haptics.dart';

class ZenNumPad extends StatelessWidget {
  final Function(int) onNumber;
  final VoidCallback onDelete;
  final VoidCallback? onSubmit;
  final VoidCallback? onSkip;
  final VoidCallback? onNegativeToggle;

  const ZenNumPad({
    super.key,
    required this.onNumber,
    required this.onDelete,
    this.onSubmit,
    this.onSkip,
    this.onNegativeToggle,
  });

  Widget _buildButton(
    BuildContext context,
    String text,
    VoidCallback onTap,
    ZenDesignTokens tokens, {
    bool isSubmit = false,
    bool isDelete = false,
    bool isSecondaryAction = false,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(ZenSpacing.xxs),
        child: _NumPadKey(
          text: text,
          onTap: () {
            if (isSubmit || isDelete) {
              ZenHaptics.medium();
            } else {
              ZenHaptics.light();
            }
            onTap();
          },
          isSubmit: isSubmit,
          isDelete: isDelete,
          isSecondaryAction: isSecondaryAction,
          tokens: tokens,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;

    Widget rightSlot;
    if (onSubmit != null) {
      rightSlot = _buildButton(
        context,
        'OK',
        onSubmit!,
        tokens,
        isSubmit: true,
      );
    } else if (onSkip != null) {
      rightSlot = _buildButton(
        context,
        'SKIP',
        onSkip!,
        tokens,
        isSecondaryAction: true,
      );
    } else {
      rightSlot = const Expanded(child: SizedBox());
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Row(
            children: [
              for (var j = 1; j <= 3; j++)
                _buildButton(
                  context,
                  '${i * 3 + j}',
                  () => onNumber(i * 3 + j),
                  tokens,
                ),
            ],
          ),
        Row(
          children: [
            _buildButton(context, 'DEL', onDelete, tokens, isDelete: true),
            _buildButton(context, '0', () => onNumber(0), tokens),
            rightSlot,
          ],
        ),
      ],
    );
  }
}

class _NumPadKey extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  final bool isSubmit;
  final bool isDelete;
  final bool isSecondaryAction;
  final ZenDesignTokens tokens;

  const _NumPadKey({
    required this.text,
    required this.onTap,
    required this.isSubmit,
    required this.isDelete,
    required this.isSecondaryAction,
    required this.tokens,
  });

  @override
  State<_NumPadKey> createState() => _NumPadKeyState();
}

class _NumPadKeyState extends State<_NumPadKey>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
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
    setState(() => _isPressed = true);
    if (!ZenAnimations.shouldReduceMotion(context)) {
      _controller.forward();
    }
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _controller.reverse();
    widget.onTap();
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = widget.tokens;

    Color bgColor;
    Color borderColor;
    Color textColor;

    if (widget.isSubmit) {
      bgColor = _isPressed ? tokens.textSoft : tokens.bandBackground;
      borderColor = tokens.bandBackground;
      textColor = tokens.bandText;
    } else if (widget.isDelete || widget.isSecondaryAction) {
      bgColor = _isPressed ? tokens.surfaceVariant : Colors.transparent;
      borderColor = _isPressed ? tokens.borderStrong : tokens.border;
      textColor = tokens.textSecondary;
    } else {
      bgColor = _isPressed ? tokens.surfaceVariant : tokens.surface;
      borderColor = _isPressed ? tokens.borderStrong : tokens.border;
      textColor = tokens.textPrimary;
    }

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
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          curve: ZenAnimations.easeOutEditorial,
          height: 64,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(color: borderColor, width: 1.0),
          ),
          child: Center(
            child: widget.isDelete
                ? Icon(
                    Icons.backspace_outlined,
                    color: textColor,
                    size: 20,
                  )
                : Text(
                    widget.text,
                    style: widget.isSubmit || widget.isSecondaryAction
                        ? ZenTypography.monoEyebrow(textColor)
                        : ZenTypography.tabular(
                            Theme.of(context).textTheme.titleLarge!.copyWith(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w500,
                                  color: textColor,
                                ),
                          ),
                  ),
          ),
        ),
      ),
    );
  }
}
