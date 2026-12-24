import 'dart:ui';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../models/ocr_text_block.dart';

/// Exception spesifik layanan OCR.
class OcrServiceException implements Exception {
  OcrServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Layanan OCR menggunakan Google ML Kit Text Recognition (script Latin).
class OcrService {
  TextRecognizer? _recognizer;

  TextRecognizer get _textRecognizer {
    return _recognizer ??= TextRecognizer(
      script: TextRecognitionScript.latin,
    );
  }

  /// Mengekstrak teks dari [InputImage] (frame kamera / file).
  Future<String> extractTextFromInputImage(InputImage inputImage) async {
    final blocks = await extractBlocksFromInputImage(inputImage);
    return blocks.map((block) => block.text).join('\n');
  }

  /// Blok teks + posisi, untuk memisahkan kemasan yang tampil bersamaan.
  Future<List<OcrTextBlock>> extractBlocksFromInputImage(
    InputImage inputImage,
  ) async {
    try {
      final recognizedText = await _textRecognizer.processImage(inputImage);
      if (recognizedText.blocks.isEmpty) {
        final fallback = recognizedText.text.trim();
        if (fallback.isEmpty) return const [];
        return [
          OcrTextBlock(text: fallback, rect: Rect.zero),
        ];
      }
      return recognizedText.blocks
          .map(
            (block) => OcrTextBlock(
              text: block.text,
              rect: block.boundingBox,
            ),
          )
          .where((block) => block.text.trim().isNotEmpty)
          .toList(growable: false);
    } catch (error) {
      throw OcrServiceException('Proses OCR gagal: $error');
    }
  }

  /// Mengekstrak teks dari file gambar pada [imagePath].
  Future<String> extractTextFromPath(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      return extractTextFromInputImage(inputImage);
    } catch (error) {
      if (error is OcrServiceException) rethrow;
      throw OcrServiceException('Proses OCR gagal: $error');
    }
  }

  /// Alias lama.
  Future<String> extractText({String? imagePath}) async {
    if (imagePath == null || imagePath.isEmpty) return '';
    return extractTextFromPath(imagePath);
  }

  /// Menutup [TextRecognizer] dan melepaskan resource native.
  Future<void> dispose() async {
    final recognizer = _recognizer;
    _recognizer = null;
    await recognizer?.close();
  }
}
