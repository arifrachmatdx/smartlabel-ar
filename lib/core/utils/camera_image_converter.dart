import 'dart:io';
import 'dart:ui' show Size;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show DeviceOrientation;
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Mengonversi [CameraImage] menjadi [InputImage] untuk ML Kit.
///
/// Mengembalikan `null` jika frame tidak dapat dikonversi (abaikan frame).
class CameraImageConverter {
  CameraImageConverter._();

  static const Map<DeviceOrientation, int> _orientations = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  /// Membangun [InputImage] dari frame kamera.
  static InputImage? fromCameraImage({
    required CameraImage image,
    required CameraDescription camera,
    required DeviceOrientation deviceOrientation,
  }) {
    try {
      final rotation = _rotation(
        camera: camera,
        deviceOrientation: deviceOrientation,
      );
      if (rotation == null) return null;

      final format = InputImageFormatValue.fromRawValue(image.format.raw);

      // Android CameraX sering YUV420_888 → konversi ke NV21.
      if (Platform.isAndroid) {
        final bytes = _androidBytes(image);
        if (bytes == null) return null;

        return InputImage.fromBytes(
          bytes: bytes,
          metadata: InputImageMetadata(
            size: Size(image.width.toDouble(), image.height.toDouble()),
            rotation: rotation,
            format: InputImageFormat.nv21,
            bytesPerRow: image.planes.first.bytesPerRow,
          ),
        );
      }

      // iOS: biasanya BGRA8888, satu plane.
      if (format == null || image.planes.isEmpty) return null;
      final plane = image.planes.first;
      return InputImage.fromBytes(
        bytes: plane.bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: rotation,
          format: format,
          bytesPerRow: plane.bytesPerRow,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  static InputImageRotation? _rotation({
    required CameraDescription camera,
    required DeviceOrientation deviceOrientation,
  }) {
    final sensorOrientation = camera.sensorOrientation;

    if (Platform.isIOS) {
      return InputImageRotationValue.fromRawValue(sensorOrientation);
    }

    if (!Platform.isAndroid) return null;

    final deviceAngle = _orientations[deviceOrientation];
    if (deviceAngle == null) {
      return InputImageRotationValue.fromRawValue(sensorOrientation);
    }

    late final int rotationCompensation;
    if (camera.lensDirection == CameraLensDirection.front) {
      rotationCompensation = (sensorOrientation + deviceAngle) % 360;
    } else {
      rotationCompensation = (sensorOrientation - deviceAngle + 360) % 360;
    }
    return InputImageRotationValue.fromRawValue(rotationCompensation);
  }

  static Uint8List? _androidBytes(CameraImage image) {
    if (image.planes.isEmpty) return null;

    // NV21 native (satu plane) — langsung pakai.
    if (image.planes.length == 1) {
      return image.planes.first.bytes;
    }

    // YUV_420_888 (3 plane) → NV21.
    if (image.planes.length >= 3) {
      return _yuv420ToNv21(image);
    }

    // Fallback: gabungkan semua plane.
    final buffer = WriteBuffer();
    for (final plane in image.planes) {
      buffer.putUint8List(plane.bytes);
    }
    return buffer.done().buffer.asUint8List();
  }

  /// Konversi sederhana YUV_420_888 → NV21.
  static Uint8List _yuv420ToNv21(CameraImage image) {
    final width = image.width;
    final height = image.height;
    final yPlane = image.planes[0];
    final uPlane = image.planes[1];
    final vPlane = image.planes[2];

    final ySize = width * height;
    final uvSize = width * height ~/ 2;
    final nv21 = Uint8List(ySize + uvSize);

    final yBytes = yPlane.bytes;
    final yRowStride = yPlane.bytesPerRow;
    var out = 0;
    for (var row = 0; row < height; row++) {
      final start = row * yRowStride;
      nv21.setRange(out, out + width, yBytes, start);
      out += width;
    }

    final vBytes = vPlane.bytes;
    final uBytes = uPlane.bytes;
    final vRowStride = vPlane.bytesPerRow;
    final uRowStride = uPlane.bytesPerRow;
    final vPixelStride = vPlane.bytesPerPixel ?? 1;
    final uPixelStride = uPlane.bytesPerPixel ?? 1;
    final uvHeight = height ~/ 2;
    final uvWidth = width ~/ 2;

    var uvIndex = ySize;
    for (var row = 0; row < uvHeight; row++) {
      final vRowStart = row * vRowStride;
      final uRowStart = row * uRowStride;
      for (var col = 0; col < uvWidth; col++) {
        nv21[uvIndex++] = vBytes[vRowStart + col * vPixelStride];
        nv21[uvIndex++] = uBytes[uRowStart + col * uPixelStride];
      }
    }

    return nv21;
  }
}
