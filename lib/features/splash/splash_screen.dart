import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/zen_design_tokens.dart';
import '../../core/theme/zen_spacing.dart';
import '../../core/theme/zen_typography.dart';
import '../../core/utils/animations.dart';
import '../../providers/settings_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: ZenAnimations.easeOutEditorial,
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: ZenAnimations.easeOutEditorial,
      ),
    );

    _controller.forward();

    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) {
        context.go('/play');
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final settings = ref.watch(settingsProvider);
    final reduceMotion = ZenAnimations.shouldReduceMotion(
      context,
      animationsEnabled: settings.animationsEnabled,
    );

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Hero(
          tag: 'zenmath_logo',
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: tokens.surface,
              borderRadius: ZenRadii.mdRadius,
              border: Border.all(color: tokens.borderStrong, width: 1),
            ),
            child: Center(
              child: Text(
                'Z',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: tokens.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ),
        ),
        const SizedBox(height: ZenSpacing.lg),
        Text(
          'ZenMath',
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: tokens.textPrimary,
                fontWeight: FontWeight.w500,
              ),
        ),
        const SizedBox(height: ZenSpacing.xs),
        Text(
          'MENTAL ARITHMETIC STUDIO',
          style: ZenTypography.monoEyebrow(tokens.textSecondary),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: tokens.background,
      body: Center(
        child: reduceMotion
            ? content
            : FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: content,
                ),
              ),
      ),
    );
  }
}
