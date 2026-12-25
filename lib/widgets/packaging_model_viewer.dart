import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../core/l10n/app_text.dart';

/// Viewer 3D kemasan (GLB) untuk halaman Hasil.
class PackagingModelViewer extends StatelessWidget {
  const PackagingModelViewer({
    super.key,
    required this.assetPath,
    required this.alt,
    this.height = 320,
  });

  final String assetPath;
  final String alt;
  final double height;

  @override
  Widget build(BuildContext context) {
    return _AppModelFrame(
      height: height,
      child: FutureBuilder<ByteData>(
        future: rootBundle.load(assetPath),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          if (snapshot.hasError || snapshot.data == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  AppText.of(context).modelUnavailable,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                ),
              ),
            );
          }
          return Stack(
            fit: StackFit.expand,
            children: [
              ModelViewer(
                src: assetPath,
                alt: alt,
                autoRotate: true,
                cameraControls: true,
                backgroundColor: AppColors.surfaceMuted,
                loading: Loading.eager,
                environmentImage: 'neutral',
                exposure: 1.0,
                cameraOrbit: '25deg 72deg 105%',
                fieldOfView: '28deg',
                interpolationDecay: 100,
                interactionPrompt: InteractionPrompt.auto,
                interactionPromptStyle: InteractionPromptStyle.wiggle,
                interactionPromptThreshold: 0,
                debugLogging: false,
                innerModelViewerHtml: '''
                  <div slot="progress-bar"></div>
                  <div slot="interaction-prompt" class="orbit-hint">
                    <svg viewBox="0 0 24 24" width="48" height="48" aria-hidden="true">
                      <path
                        fill="#ffffff"
                        stroke="#2A1528"
                        stroke-width="1.6"
                        stroke-linejoin="round"
                        d="M5.2 2.8v16.2l4.1-4 3.2 7.2 2.6-1.1-3.2-7.3 5.8-.1z"/>
                    </svg>
                  </div>
                ''',
                relatedCss: '''
                  html, body {
                    background-color: #F3EBF1;
                    overflow: hidden;
                  }
                  model-viewer {
                    --progress-bar-color: transparent;
                    --progress-bar-height: 0px;
                    background-color: #F3EBF1;
                  }
                  @keyframes orbit-cursor {
                    0% { transform: translate(-32px, 6px) rotate(-12deg); }
                    50% { transform: translate(32px, -8px) rotate(12deg); }
                    100% { transform: translate(-32px, 6px) rotate(-12deg); }
                  }
                  .orbit-hint {
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    pointer-events: none;
                  }
                  .orbit-hint svg {
                    filter: drop-shadow(0 2px 6px rgba(42, 21, 40, 0.45));
                    animation: orbit-cursor 1.7s ease-in-out infinite;
                  }
                ''',
                relatedJs: '''
                  const viewer = document.querySelector('model-viewer');
                  if (viewer) {
                    viewer.setAttribute('tone-mapping', 'commerce');
                    viewer.setAttribute('shadow-intensity', '0.22');
                    viewer.setAttribute('shadow-softness', '1');
                  }
                ''',
              ),
              const Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: IgnorePointer(child: _RotateHintChip()),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AppModelFrame extends StatelessWidget {
  const _AppModelFrame({
    required this.child,
    required this.height,
  });

  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: child,
      ),
    );
  }
}

class _RotateHintChip extends StatelessWidget {
  const _RotateHintChip();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: AppColors.onSurface.withValues(alpha: 0.12),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.touch_app_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                AppText.of(context).geserUntukMemutar,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
