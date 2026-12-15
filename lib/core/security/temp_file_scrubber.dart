import 'dart:io';

/// Zero-Disk-Leakage Temp File Scrubber (OWASP MASVS L2).
///
/// Deletes temporary file copies created by `file_picker` or the camera in
/// cache/temp directories immediately after the upload/OCR request completes.
class TempFileScrubber {
  TempFileScrubber._();

  static Future<void> scrubIfTemporary(String? filePath) async {
    if (filePath == null || filePath.trim().isEmpty) return;
    try {
      final normalized = filePath.toLowerCase();
      final sysTemp = Directory.systemTemp.path.toLowerCase();
      final isTempCopy = normalized.startsWith(sysTemp) ||
          normalized.contains('/cache/') ||
          normalized.contains('/file_picker/') ||
          normalized.contains('/tmp/');
      if (!isTempCopy) return;

      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort cleanup; never crash user flows if OS already purged cache.
    }
  }
}
