import 'dart:ui';

/// Satu blok teks OCR beserta posisi di frame kamera.
class OcrTextBlock {
  const OcrTextBlock({
    required this.text,
    required this.rect,
  });

  final String text;
  final Rect rect;

  Offset get center => rect.center;
}
