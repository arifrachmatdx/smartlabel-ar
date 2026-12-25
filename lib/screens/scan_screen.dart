import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../core/l10n/app_text.dart';
import '../core/l10n/scan_notice.dart';
import '../core/models/parameter_result.dart';
import '../core/models/scan_result.dart';
import '../core/services/scan_capture_controller.dart';
import 'hasil_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({
    super.key,
    this.showAppBar = true,
    this.activateCamera = true,
    this.onScanComplete,
    this.onClose,
  });

  final bool showAppBar;
  final bool activateCamera;
  final ValueChanged<ScanResult>? onScanComplete;
  final VoidCallback? onClose;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  late final ScanCaptureController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = ScanCaptureController()..addListener(_onControllerUpdate);
    if (widget.activateCamera) {
      _controller.initialize(autoStart: true);
    }
  }

  @override
  void didUpdateWidget(covariant ScanScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.activateCamera && !oldWidget.activateCamera) {
      _controller.initialize(autoStart: true);
    } else if (!widget.activateCamera && oldWidget.activateCamera) {
      _controller.handleAppPaused();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!widget.activateCamera) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _controller.handleAppPaused();
    } else if (state == AppLifecycleState.resumed) {
      _controller.handleAppResumed();
    }
  }

  void _onControllerUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller
      ..removeListener(_onControllerUpdate)
      ..dispose();
    super.dispose();
  }

  Future<void> _finishScan() async {
    final result = await _controller.finishScan(restartAfter: false);
    if (!mounted || result == null) return;

    widget.onScanComplete?.call(result);
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => HasilScreen(
          scanResult: result,
        ),
      ),
    );

    if (!mounted) return;
    widget.onClose?.call();
  }

  Future<void> _openAppSettings() async {
    await openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final found = _controller.foundCount;
    final total = _controller.totalParameters;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.black,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        extendBody: true,
        extendBodyBehindAppBar: true,
        appBar: widget.showAppBar
            ? AppBar(
                title: Text(AppText.of(context).scan),
                backgroundColor: Colors.black54,
                foregroundColor: Colors.white,
              )
            : null,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Colors.black),
            _FullscreenCameraPreview(controller: _controller),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: topInset + 120,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black87, Colors.transparent],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 200 + bottomInset,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black87, Colors.transparent],
                  ),
                ),
              ),
            ),
            Positioned(
              top: topInset + AppSpacing.sm,
              left: AppSpacing.md,
              right: AppSpacing.md,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (widget.onClose != null) ...[
                        IconButton(
                          onPressed: widget.onClose,
                          tooltip: AppText.of(context).close,
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black45,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.close_rounded),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      Expanded(child: _StatusChip(controller: _controller)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _ProgressChip(found: found, total: total),
                  if (_controller.isProductLocked &&
                      _controller.lockedProduct != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _FocusChip(productName: _controller.lockedProduct!.name),
                  ],
                ],
              ),
            ),
            if (_controller.foundParameters.isNotEmpty)
              Positioned(
                left: AppSpacing.md,
                right: AppSpacing.md,
                bottom: 120 + bottomInset,
                child: _FoundParametersPanel(
                  parameters: _controller.foundParameters,
                ),
              ),
            Positioned(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: AppSpacing.md + bottomInset,
              child: _ScanActions(
                controller: _controller,
                onFinish: _finishScan,
                onOpenSettings: _openAppSettings,
                onRetryCamera: () => _controller.initialize(autoStart: true),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.controller});

  final ScanCaptureController controller;

  @override
  Widget build(BuildContext context) {
    final isError = controller.state == ScanCaptureState.error;
    final isLoading =
        controller.state == ScanCaptureState.initializingCamera ||
            controller.state == ScanCaptureState.processingFrame;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(
          color: isError ? AppColors.statusVerify : Colors.white24,
        ),
      ),
      child: Row(
        children: [
          if (isLoading)
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          else
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : controller.isScanActive
                      ? Icons.document_scanner_outlined
                      : Icons.info_outline_rounded,
              size: 16,
              color: isError ? AppColors.statusVerify : Colors.white,
            ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              AppText.of(context).scanNotice(controller.notice),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressChip extends StatelessWidget {
  const _ProgressChip({required this.found, required this.total});

  final int found;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              AppText.of(context).foundParameters(found, total),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          Text(
            '${total == 0 ? 0 : ((found / total) * 100).round()}%',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _FocusChip extends StatelessWidget {
  const _FocusChip({required this.productName});

  final String productName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_rounded, size: 16, color: Colors.white),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              AppText.of(context).focusLabel(productName),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FoundParametersPanel extends StatelessWidget {
  const _FoundParametersPanel({required this.parameters});

  final List<ParameterResult> parameters;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.72),
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppText.of(context).parametersFoundTitle,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Colors.white,
                  ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: parameters
                  .map(
                    (p) => Chip(
                      visualDensity: VisualDensity.compact,
                      backgroundColor: AppColors.statusFoundBg,
                      label: Text(
                        AppText.of(context).parameterName(p.parameterName),
                        style: const TextStyle(
                          color: AppColors.statusFound,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanActions extends StatelessWidget {
  const _ScanActions({
    required this.controller,
    required this.onFinish,
    this.onOpenSettings,
    this.onRetryCamera,
  });

  final ScanCaptureController controller;
  final VoidCallback onFinish;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onRetryCamera;

  @override
  Widget build(BuildContext context) {
    final busy = controller.state == ScanCaptureState.initializingCamera;
    final permissionDenied = controller.isCameraPermissionDenied &&
        controller.state == ScanCaptureState.error;

    if (permissionDenied) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.icon(
              onPressed: onOpenSettings,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryDark,
              ),
              icon: const Icon(Icons.settings_rounded),
              label: Text(AppText.of(context).bukaPengaturan),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: busy ? null : onRetryCamera,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white70),
              ),
              child: Text(AppText.of(context).cobaLagiKamera),
            ),
          ),
        ],
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton(
        onPressed: busy ? null : onFinish,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.primaryDark,
          disabledBackgroundColor: Colors.white24,
        ),
        child: Text(AppText.of(context).deteksiKemasan),
      ),
    );
  }
}

class _FullscreenCameraPreview extends StatelessWidget {
  const _FullscreenCameraPreview({required this.controller});

  final ScanCaptureController controller;

  @override
  Widget build(BuildContext context) {
    final camera = controller.cameraController;

    if (controller.state == ScanCaptureState.initializingCamera) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (controller.isCameraPreviewReady &&
        camera != null &&
        camera.value.isInitialized) {
      return SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: camera.value.previewSize?.height ?? 1,
            height: camera.value.previewSize?.width ?? 1,
            child: CameraPreview(camera),
          ),
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text(
          AppText.of(context).scanNotice(
            controller.errorMessage == null
                ? const ScanNotice(ScanNoticeKind.previewUnavailable)
                : controller.notice,
          ),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white70,
              ),
        ),
      ),
    );
  }
}
