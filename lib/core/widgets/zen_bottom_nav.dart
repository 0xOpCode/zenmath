import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/progress_provider.dart';
import '../theme/zen_design_tokens.dart';
import '../theme/zen_spacing.dart';
import '../utils/animations.dart';
import '../utils/haptics.dart';

class ScaffoldWithNavBar extends ConsumerWidget {
  final Widget child;

  const ScaffoldWithNavBar({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final selectedIndex = _calculateSelectedIndex(context);

    return Scaffold(
      backgroundColor: tokens.background,
      extendBody: true,
      body: child,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
          child: Container(
            height: 60,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: tokens.navBarSurface,
              borderRadius: ZenRadii.fullRadius,
              border: Border.all(
                color: tokens.borderStrong,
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
            child: Row(
              children: [
                Expanded(
                  child: _NavBarItem(
                    icon: Icons.play_arrow_outlined,
                    label: 'Play',
                    isSelected: selectedIndex == 0,
                    onTap: () {
                      ZenHaptics.selection();
                      if (selectedIndex != 0) {
                        context.go('/play');
                      } else {
                        ref
                            .read(activeTabReselectProvider.notifier)
                            .update((s) => (tabIndex: 0, nonce: s.nonce + 1));
                      }
                    },
                    tokens: tokens,
                  ),
                ),
                Expanded(
                  child: _NavBarItem(
                    icon: Icons.history_outlined,
                    label: 'History',
                    isSelected: selectedIndex == 1,
                    onTap: () {
                      ZenHaptics.selection();
                      if (selectedIndex != 1) {
                        context.go('/history');
                      } else {
                        ref
                            .read(activeTabReselectProvider.notifier)
                            .update((s) => (tabIndex: 1, nonce: s.nonce + 1));
                      }
                    },
                    tokens: tokens,
                  ),
                ),
                Expanded(
                  child: _NavBarItem(
                    icon: Icons.insights_outlined,
                    label: 'Stats',
                    isSelected: selectedIndex == 2,
                    onTap: () {
                      ZenHaptics.selection();
                      if (selectedIndex != 2) {
                        context.go('/stats');
                      } else {
                        ref
                            .read(activeTabReselectProvider.notifier)
                            .update((s) => (tabIndex: 2, nonce: s.nonce + 1));
                      }
                    },
                    tokens: tokens,
                  ),
                ),
              ],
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
    final reduceMotion = ZenAnimations.shouldReduceMotion(context);
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 220);
    final inkColor = isSelected ? tokens.bandText : tokens.textSecondary;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: duration,
        curve: ZenAnimations.easeOutEditorial,
        height: double.infinity,
        decoration: BoxDecoration(
          color: isSelected ? tokens.bandBackground : Colors.transparent,
          borderRadius: ZenRadii.fullRadius,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: inkColor, size: 19),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: inkColor,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
