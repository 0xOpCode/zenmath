import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/zen_design_tokens.dart';
import '../theme/zen_spacing.dart';
import '../theme/zen_typography.dart';

class ZenToast {
  static OverlayEntry? _activeEntry;
  static Timer? _dismissTimer;

  static void show(BuildContext context, String message) {
    _dismissTimer?.cancel();
    _activeEntry?.remove();
    _activeEntry = null;

    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    final tokens = Theme.of(context).extension<ZenDesignTokens>();
    if (tokens == null) return;

    final bottomPadding = MediaQuery.of(context).padding.bottom;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => Positioned(
        left: 24,
        right: 24,
        bottom: bottomPadding + 96,
        child: IgnorePointer(
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: tokens.bandBackground,
                  borderRadius: ZenRadii.fullRadius,
                  border: Border.all(
                    color: tokens.borderStrong,
                    width: 1.0,
                  ),
                ),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: ZenTypography.tabular(
                    Theme.of(ctx).textTheme.bodyMedium!.copyWith(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: tokens.bandText,
                        ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    _activeEntry = entry;
    overlay.insert(entry);

    _dismissTimer = Timer(const Duration(milliseconds: 2200), () {
      if (_activeEntry == entry) {
        entry.remove();
        _activeEntry = null;
      }
    });
  }
}
