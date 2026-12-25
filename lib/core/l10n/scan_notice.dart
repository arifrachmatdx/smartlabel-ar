/// Pesan status pemindaian yang diterjemahkan di antarmuka.
enum ScanNoticeKind {
  openScan,
  preparingCamera,
  cameraReady,
  scanning,
  processingText,
  newPackage,
  focusPackage,
  newParameter,
  foundNamed,
  scanningCount,
  paused,
  finished,
  startFailed,
  openFailed,
  permissionDenied,
  noCamera,
  cameraNotReady,
  missingPlugin,
  cameraFailed,
  previewUnavailable,
  pluginError,
}

class ScanNotice {
  const ScanNotice(
    this.kind, {
    this.detail,
    this.found = 0,
    this.total = 0,
  });

  final ScanNoticeKind kind;
  final String? detail;
  final int found;
  final int total;
}
