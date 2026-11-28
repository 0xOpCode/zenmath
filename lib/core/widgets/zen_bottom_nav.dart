import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/zen_design_tokens.dart';
import '../theme/zen_spacing.dart';
import '../utils/animations.dart';
import '../utils/haptics.dart';

class ScaffoldWithNavBar extends StatelessWidget {
  final Widget child;

  const ScaffoldWithNavBar({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;

    return Scaffold(
      backgroundColor: tokens.background,
      extendBody: true,
      body: child,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Container(
            decoration: BoxDecoration(
              color: tokens.navBarSurface,
              borderRadius: ZenRadii.fullRadius,
              border: Border.all(
                color: tokens.border,
                width: 1.0,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A141413),
                  blurRadius: 2,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavBarItem(
                    icon: Icons.play_arrow_outlined,
                    label: 'Play',
                    isSelected: _calculateSelectedIndex(context) == 0,
                    onTap: () {
                      ZenHaptics.selection();
                      context.go('/play');
                    },
                    tokens: tokens,
                  ),
                  _NavBarItem(
                    icon: Icons.history_outlined,
                    label: 'History',
                    isSelected: _calculateSelectedIndex(context) == 1,
                    onTap: () {
                      ZenHaptics.selection();
                      context.go('/history');
                    },
                    tokens: tokens,
                  ),
                  _NavBarItem(
                    icon: Icons.bar_chart_outlined,
                    label: 'Stats',
                    isSelected: _calculateSelectedIndex(context) == 2,
                    onTap: () {
                      ZenHaptics.selection();
                      context.go('/stats');
                    },
                    tokens: tokens,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/play')) return 0;
    if (location.startsWith('/history')) return 1;
    if (location.startsWith('/stats')) return 2;
    return 0;
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final ZenDesignTokens tokens;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? tokens.textPrimary : tokens.textSecondary;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 3),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
          ),
          const SizedBox(height: 4),
          AnimatedOpacity(
            opacity: isSelected ? 1.0 : 0.0,
            duration: ZenAnimations.tapFeedback,
            curve: ZenAnimations.easeOutEditorial,
            child: Container(
              width: 16,
              height: 2,
              color: tokens.primary,
            ),
          ),
        ],
      ),
    );
  }
}
