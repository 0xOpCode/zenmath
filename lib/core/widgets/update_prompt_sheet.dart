import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/settings_provider.dart';
import '../services/platform_bridge.dart';
import '../services/update_service.dart';
import '../theme/zen_design_tokens.dart';
import '../theme/zen_spacing.dart';
import '../theme/zen_typography.dart';
import 'zen_bottom_sheet.dart';
import 'zen_button.dart';
import 'zen_progress_line.dart';
import 'zen_toast.dart';

class UpdatePromptSheet extends StatefulWidget {
  final ReleaseInfo release;
  final WidgetRef ref;

  const UpdatePromptSheet({
    super.key,
    required this.release,
    required this.ref,
  });

  static Future<void> show(
    BuildContext context, {
    required ReleaseInfo release,
    required WidgetRef ref,
  }) {
    return ZenBottomSheet.show<void>(
      context,
      child: UpdatePromptSheet(release: release, ref: ref),
    );
  }

  static Future<bool> showPermissionSheet(BuildContext context) async {
    final result = await ZenBottomSheet.show<bool>(
      context,
      child: const _InstallPermissionSheet(),
    );
    return result ?? false;
  }

  @override
  State<UpdatePromptSheet> createState() => _UpdatePromptSheetState();
}

class _UpdatePromptSheetState extends State<UpdatePromptSheet> {
  bool _isDownloading = false;
  bool _isInstalling = false;
  double _progress = 0.0;
  String? _errorMessage;

  String _formatSizeMb(int bytes) {
    if (bytes <= 0) return 'APK';
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  Future<void> _handleUpdateNow() async {
    if (_isDownloading || _isInstalling) return;

    setState(() {
      _errorMessage = null;
    });

    try {
      final canInstall = await PlatformBridge.canRequestPackageInstalls();
      if (!canInstall) {
        if (!mounted) return;
        await UpdatePromptSheet.showPermissionSheet(context);
        return;
      }

      setState(() {
        _isDownloading = true;
        _progress = 0.0;
      });

      final apkPath = await UpdateService.downloadApk(
        widget.release.apkDownloadUrl,
        onProgress: (p) {
          if (mounted) {
            setState(() => _progress = p);
          }
        },
      );

      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _isInstalling = true;
      });

      final status = await PlatformBridge.installApk(
        apkPath,
        commitOnStop: false,
      );

      if (!mounted) return;
      if (status == 'permission_required') {
        setState(() => _isInstalling = false);
        await UpdatePromptSheet.showPermissionSheet(context);
        return;
      }

      Navigator.of(context).pop();
      if (status == 'queued_on_stop') {
        ZenToast.show(context, 'Update ready. It will install when you leave the app.');
      } else if (status == 'committed' || status == 'pending_user_action') {
        ZenToast.show(context, 'Installing update...');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _isInstalling = false;
        _errorMessage = 'Could not download or install update. Please try again.';
      });
    }
  }

  Future<void> _handleRemindLater() async {
    await widget.ref
        .read(settingsProvider.notifier)
        .snoozeUpdatesFor(const Duration(hours: 24));
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleSkipVersion() async {
    await widget.ref
        .read(settingsProvider.notifier)
        .skipUpdateTag(widget.release.tagName);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;
    final notes = widget.release.body.trim();
    final isBusy = _isDownloading || _isInstalling;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'UPDATE AVAILABLE',
              style: ZenTypography.monoEyebrow(tokens.primary),
            ),
            Text(
              _formatSizeMb(widget.release.apkSizeBytes),
              style: ZenTypography.monoEyebrow(tokens.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: ZenSpacing.xs),
        Text(
          'ZenMath ${widget.release.tagName}',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: tokens.textPrimary,
              ),
        ),
        if (notes.isNotEmpty) ...[
          const SizedBox(height: ZenSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 160),
            child: SingleChildScrollView(
              child: Text(
                notes,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: tokens.textSecondary,
                      height: 1.45,
                    ),
              ),
            ),
          ),
        ],
        if (_errorMessage != null) ...[
          const SizedBox(height: ZenSpacing.md),
          Text(
            _errorMessage!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: tokens.error,
                ),
          ),
        ],
        if (isBusy) ...[
          const SizedBox(height: ZenSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isInstalling ? 'PREPARING INSTALLER' : 'DOWNLOADING APK',
                style: ZenTypography.monoEyebrow(tokens.textSecondary),
              ),
              Text(
                _isInstalling
                    ? '100%'
                    : '${(_progress * 100).clamp(0, 100).round()}%',
                style: ZenTypography.tabular(
                  ZenTypography.monoEyebrow(tokens.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: ZenSpacing.sm),
          ZenProgressLine(
            progress: _isInstalling ? 1.0 : _progress,
            height: 3.0,
          ),
        ] else ...[
          const SizedBox(height: ZenSpacing.xl),
          SizedBox(
            width: double.infinity,
            child: ZenButton(
              label: 'Update Now',
              onPressed: _handleUpdateNow,
            ),
          ),
          const SizedBox(height: ZenSpacing.sm),
          Row(
            children: [
              Expanded(
                child: ZenButton(
                  label: 'Remind Me Later',
                  variant: ZenButtonVariant.secondary,
                  onPressed: _handleRemindLater,
                ),
              ),
              const SizedBox(width: ZenSpacing.sm),
              Expanded(
                child: ZenButton(
                  label: 'Skip This Version',
                  variant: ZenButtonVariant.ghost,
                  onPressed: _handleSkipVersion,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _InstallPermissionSheet extends StatelessWidget {
  const _InstallPermissionSheet();

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<ZenDesignTokens>()!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'INSTALL PERMISSION',
          style: ZenTypography.monoEyebrow(tokens.primary),
        ),
        const SizedBox(height: ZenSpacing.xs),
        Text(
          'Allow app updates from GitHub',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: tokens.textPrimary,
              ),
        ),
        const SizedBox(height: ZenSpacing.sm),
        Text(
          'ZenMath delivers updates directly from GitHub Releases instead of an app store. Android requires permission to install unknown apps for ZenMath to apply updates.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: tokens.textSecondary,
                height: 1.45,
              ),
        ),
        const SizedBox(height: ZenSpacing.xl),
        SizedBox(
          width: double.infinity,
          child: ZenButton(
            label: 'Open Install Settings',
            onPressed: () async {
              await PlatformBridge.openInstallPermissionSettings();
              if (context.mounted) {
                Navigator.of(context).pop(true);
              }
            },
          ),
        ),
        const SizedBox(height: ZenSpacing.sm),
        SizedBox(
          width: double.infinity,
          child: ZenButton(
            label: 'Not Now',
            variant: ZenButtonVariant.ghost,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ),
      ],
    );
  }
}
