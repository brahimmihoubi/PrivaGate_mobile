import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Adjustments mirroring web `DocumentStudio` scanner controls.
class ImagePrepAdjustments {
  final int rotation; // 0, 90, 180, 270
  final int contrast; // 70..180 (default 115)
  final int brightness; // -30..30 (default 5)
  final bool grayscale;

  const ImagePrepAdjustments({
    this.rotation = 0,
    this.contrast = 115,
    this.brightness = 5,
    this.grayscale = true,
  });

  ImagePrepAdjustments copyWith({
    int? rotation,
    int? contrast,
    int? brightness,
    bool? grayscale,
  }) {
    return ImagePrepAdjustments(
      rotation: rotation ?? this.rotation,
      contrast: contrast ?? this.contrast,
      brightness: brightness ?? this.brightness,
      grayscale: grayscale ?? this.grayscale,
    );
  }
}

/// Output of the pure-Dart PNG normalization, pixel luminance, and inverted
/// threshold pipeline (`preparePngForOcr` equivalent).
class ProcessedImageResult {
  final Uint8List initialPng;
  final Uint8List luminancePng;
  final Uint8List thresholdPng;
  final int width;
  final int height;

  const ProcessedImageResult({
    required this.initialPng,
    required this.luminancePng,
    required this.thresholdPng,
    required this.width,
    required this.height,
  });
}

/// Pure-Dart / `dart:ui` image normalization, pixel luminance analysis, and
/// inverted threshold mapping mirroring web `DocumentStudio.preparePngForOcr`.
class OnDeviceImageProcessor {
  OnDeviceImageProcessor._();

  static const int _maxDimension = 720;

  static bool isImageFilename(String fileName) {
    final lower = fileName.toLowerCase();
    return lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.gif') ||
        lower.endsWith('.bmp');
  }

  /// Renders [text] onto a white document canvas PNG (analogous to web
  /// `renderTextPagesToPng` for page 1).
  static Future<Uint8List> renderTextToPng(
    String text, {
    int width = 720,
    int height = 900,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    final bgPaint = Paint()..color = const Color(0xFFFFFFFF);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      bgPaint,
    );

    final headerPainter = TextPainter(
      text: const TextSpan(
        text: 'Document preview — page 1',
        style: TextStyle(
          color: Color(0xFF102235),
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width - 72.0);
    headerPainter.paint(canvas, const Offset(36, 36));

    final bodyText = text.trim().isEmpty ? ' ' : text;
    final bodyPainter = TextPainter(
      text: TextSpan(
        text: bodyText,
        style: const TextStyle(
          color: Color(0xFF102235),
          fontSize: 15,
          height: 1.5,
        ),
      ),
      textDirection: _containsArabic(bodyText)
          ? TextDirection.rtl
          : TextDirection.ltr,
      maxLines: 28,
      ellipsis: '...',
    )..layout(maxWidth: width - 72.0);
    bodyPainter.paint(canvas, const Offset(36, 82));

    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();
    return byteData!.buffer.asUint8List();
  }

  static bool _containsArabic(String text) =>
      RegExp(r'[\u0600-\u06FF]').hasMatch(text);

  /// Runs the exact 3-step pixel preparation pass:
  /// 1. PNG normalization (scale + rotation)
  /// 2. Pixel luminance analysis (`luminance` phase, 0.0 -> 1.0)
  /// 3. Inverted threshold mapping (`threshold` phase, 0.0 -> 1.0)
  static Future<ProcessedImageResult> preparePngForOcr(
    Uint8List sourceBytes, {
    ImagePrepAdjustments adjustments = const ImagePrepAdjustments(),
    FutureOr<void> Function(String phase, double progress)? onProgress,
  }) async {
    final codec = await ui.instantiateImageCodec(sourceBytes);
    final frame = await codec.getNextFrame();
    final decoded = frame.image;

    final scale = math.min(
      1.0,
      _maxDimension / math.max(decoded.width, decoded.height),
    );
    final targetW = math.max(1, (decoded.width * scale).round());
    final targetH = math.max(1, (decoded.height * scale).round());

    final normalizedImage = await _renderNormalizedImage(
      decoded,
      targetW,
      targetH,
      adjustments.rotation,
    );
    decoded.dispose();
    codec.dispose();

    final initialPngBytes = (await normalizedImage.toByteData(
      format: ui.ImageByteFormat.png,
    ))!
        .buffer
        .asUint8List();

    final rgbaByteData = await normalizedImage.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );
    final w = normalizedImage.width;
    final h = normalizedImage.height;
    normalizedImage.dispose();

    final pixels = Uint8List.fromList(rgbaByteData!.buffer.asUint8List());
    final contrastFactor = adjustments.contrast / 100.0;
    const chunkRows = 48;

    // Phase 1: Pixel luminance analysis
    for (var row = 0; row < h; row += chunkRows) {
      final end = math.min(h, row + chunkRows);
      for (var y = row; y < end; y++) {
        for (var x = 0; x < w; x++) {
          final offset = (y * w + x) * 4;
          var r = ((pixels[offset] - 128) * contrastFactor +
                  128 +
                  adjustments.brightness)
              .clamp(0.0, 255.0);
          var g = ((pixels[offset + 1] - 128) * contrastFactor +
                  128 +
                  adjustments.brightness)
              .clamp(0.0, 255.0);
          var b = ((pixels[offset + 2] - 128) * contrastFactor +
                  128 +
                  adjustments.brightness)
              .clamp(0.0, 255.0);
          if (adjustments.grayscale) {
            final gray = 0.299 * r + 0.587 * g + 0.114 * b;
            r = g = b = gray;
          }
          final lum = (0.299 * r + 0.587 * g + 0.114 * b).round().clamp(0, 255);
          pixels[offset] = lum;
          pixels[offset + 1] = lum;
          pixels[offset + 2] = lum;
          pixels[offset + 3] = 255;
        }
      }
      if (onProgress != null) {
        await onProgress('luminance', end / h);
      }
    }

    final luminancePngBytes = await _rgbaToPng(pixels, w, h);

    // Phase 2: Inverted threshold mapping (light >= 128 -> 0, dark -> 255)
    final thresholdPixels = Uint8List.fromList(pixels);
    for (var row = 0; row < h; row += chunkRows) {
      final end = math.min(h, row + chunkRows);
      for (var y = row; y < end; y++) {
        for (var x = 0; x < w; x++) {
          final offset = (y * w + x) * 4;
          final outVal = thresholdPixels[offset] >= 128 ? 0 : 255;
          thresholdPixels[offset] = outVal;
          thresholdPixels[offset + 1] = outVal;
          thresholdPixels[offset + 2] = outVal;
          thresholdPixels[offset + 3] = 255;
        }
      }
      if (onProgress != null) {
        await onProgress('threshold', end / h);
      }
    }

    final thresholdPngBytes = await _rgbaToPng(thresholdPixels, w, h);

    return ProcessedImageResult(
      initialPng: initialPngBytes,
      luminancePng: luminancePngBytes,
      thresholdPng: thresholdPngBytes,
      width: w,
      height: h,
    );
  }

  static Future<ui.Image> _renderNormalizedImage(
    ui.Image source,
    int targetW,
    int targetH,
    int rotationDegrees,
  ) async {
    final normalizedAngle = ((rotationDegrees % 360) + 360) % 360;
    final perpendicular = normalizedAngle % 180 != 0;
    final outW = perpendicular ? targetH : targetW;
    final outH = perpendicular ? targetW : targetH;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    canvas.drawRect(
      Rect.fromLTWH(0, 0, outW.toDouble(), outH.toDouble()),
      Paint()..color = const Color(0xFFFFFFFF),
    );

    canvas.save();
    canvas.translate(outW / 2.0, outH / 2.0);
    canvas.rotate(normalizedAngle * math.pi / 180.0);
    canvas.drawImageRect(
      source,
      Rect.fromLTWH(0, 0, source.width.toDouble(), source.height.toDouble()),
      Rect.fromLTWH(
        -targetW / 2.0,
        -targetH / 2.0,
        targetW.toDouble(),
        targetH.toDouble(),
      ),
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.restore();

    final picture = recorder.endRecording();
    final image = await picture.toImage(outW, outH);
    picture.dispose();
    return image;
  }

  static Future<Uint8List> _rgbaToPng(
    Uint8List rgbaPixels,
    int width,
    int height,
  ) async {
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      rgbaPixels,
      width,
      height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    final image = await completer.future;
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return byteData!.buffer.asUint8List();
  }
}
