import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:privagate_mobile/core/engine/on_device_protection_engine.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';

enum ExportFormat {
  txt('txt', 'TXT'),
  md('md', 'MD'),
  pdf('pdf', 'PDF'),
  docx('docx', 'DOCX'),
  json('json', 'JSON');

  final String extension;
  final String label;

  const ExportFormat(this.extension, this.label);
}

enum AiPromptPreset {
  none('none', 'None'),
  financialAnalysis('financial_analysis', 'Financial Analysis'),
  legalSummary('legal_summary', 'Legal Summary'),
  translation('translation', 'Translation');

  final String key;
  final String label;

  const AiPromptPreset(this.key, this.label);

  String? get promptText {
    switch (this) {
      case AiPromptPreset.none:
        return null;
      case AiPromptPreset.financialAnalysis:
        return 'Analyze this anonymized Algerian banking document, summarize amounts and timelines, and do not attempt to re-identify masked tokens.';
      case AiPromptPreset.legalSummary:
        return 'Provide a concise legal & compliance summary of this Law 18-07 / 25-11 anonymized banking text while preserving all bracketed placeholders.';
      case AiPromptPreset.translation:
        return 'Translate this anonymized banking document accurately while keeping every bracketed placeholder (e.g. [PERSON_1], [RIB_1]) verbatim.';
    }
  }
}

class LocalExportRequest {
  final String protectedText;
  final ExportFormat format;
  final String filename;
  final ProtectionMode mode;
  final Map<String, int> countsByType;
  final bool includeComplianceHeader;
  final bool includeEntitySummary;
  final AiPromptPreset promptPreset;
  final String? certId;
  final String engineVersion;

  const LocalExportRequest({
    required this.protectedText,
    required this.format,
    required this.filename,
    required this.mode,
    required this.countsByType,
    required this.includeComplianceHeader,
    required this.includeEntitySummary,
    required this.promptPreset,
    this.certId,
    this.engineVersion = 'local-dart-1.0',
  });
}

class LocalExportOutput {
  final String fullFilename;
  final String previewText;
  final Uint8List bytes;
  final String sha256Hash;
  final String mimeType;

  const LocalExportOutput({
    required this.fullFilename,
    required this.previewText,
    required this.bytes,
    required this.sha256Hash,
    required this.mimeType,
  });
}

/// Pure-Dart offline multi-format export builder (`TXT`, `MD`, `JSON`, `PDF`, `DOCX`).
///
/// Runs inside `Isolate.run(...)` with zero external dependencies and computes a
/// fresh SHA-256 fingerprint over the final prepared bytes.
class LocalExportFormatter {
  LocalExportFormatter._();

  static const String complianceStamp =
      'Protected by PRIVAGATE • Law 18-07 & 25-11 Compliant';

  static Future<LocalExportOutput> format(LocalExportRequest request) {
    return Isolate.run(() => formatSync(request));
  }

  static LocalExportOutput formatSync(LocalExportRequest request) {
    final safeBase = request.filename.trim().isEmpty
        ? 'PRIVAGATE_Protected'
        : request.filename.trim();
    final fullName = safeBase.endsWith('.${request.format.extension}')
        ? safeBase
        : '$safeBase.${request.format.extension}';

    final preview = composePlainDocument(request);

    late final Uint8List bytes;
    late final String mime;
    switch (request.format) {
      case ExportFormat.txt:
        bytes = Uint8List.fromList(utf8.encode(preview));
        mime = 'text/plain';
      case ExportFormat.md:
        final md = _composeMarkdown(request);
        bytes = Uint8List.fromList(utf8.encode(md));
        mime = 'text/markdown';
      case ExportFormat.json:
        final jsonStr = _composeJson(request, preview);
        bytes = Uint8List.fromList(utf8.encode(jsonStr));
        mime = 'application/json';
      case ExportFormat.pdf:
        bytes = _buildMinimalPdf(preview, title: safeBase);
        mime = 'application/pdf';
      case ExportFormat.docx:
        bytes = _buildMinimalDocx(preview, title: safeBase);
        mime =
            'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    }

    final sha = OnDeviceSha256.digestBytes(bytes);

    return LocalExportOutput(
      fullFilename: fullName,
      previewText: request.format == ExportFormat.md
          ? _composeMarkdown(request)
          : (request.format == ExportFormat.json
              ? _composeJson(request, preview)
              : preview),
      bytes: bytes,
      sha256Hash: sha,
      mimeType: mime,
    );
  }

  static String composePlainDocument(LocalExportRequest request) {
    final buf = StringBuffer();
    if (request.includeComplianceHeader) {
      buf.writeln(complianceStamp);
      if (request.certId != null) {
        buf.writeln(
          'Certificate: ${request.certId} | Mode: ${request.mode.label}',
        );
      }
      buf.writeln('---');
    }
    final prompt = request.promptPreset.promptText;
    if (prompt != null) {
      buf.writeln('PROMPT: $prompt');
      buf.writeln();
    }
    buf.writeln(request.protectedText.trim());
    if (request.includeEntitySummary && request.countsByType.isNotEmpty) {
      buf.writeln();
      buf.writeln('---');
      final summary = request.countsByType.entries
          .map((e) => '${e.key}: ${e.value}')
          .join(', ');
      buf.writeln('Masked Entities (Zero-PII): $summary');
    }
    return buf.toString().trimRight();
  }

  static String _composeMarkdown(LocalExportRequest request) {
    final buf = StringBuffer();
    buf.writeln('# ${request.filename}');
    if (request.includeComplianceHeader) {
      buf.writeln();
      buf.writeln('> **$complianceStamp**');
      if (request.certId != null) {
        buf.writeln('> Certificate: `${request.certId}` • Mode: `${request.mode.label}`');
      }
    }
    final prompt = request.promptPreset.promptText;
    if (prompt != null) {
      buf.writeln();
      buf.writeln('## AI Prompt Wrapper');
      buf.writeln(prompt);
    }
    buf.writeln();
    buf.writeln('## Protected Content');
    buf.writeln();
    buf.writeln(request.protectedText.trim());
    if (request.includeEntitySummary && request.countsByType.isNotEmpty) {
      buf.writeln();
      buf.writeln('## Entity Summary (Zero-PII)');
      buf.writeln();
      buf.writeln('| Entity Type | Count |');
      buf.writeln('| :--- | :---: |');
      for (final entry in request.countsByType.entries) {
        buf.writeln('| `${entry.key}` | ${entry.value} |');
      }
    }
    return buf.toString().trimRight();
  }

  static String _composeJson(LocalExportRequest request, String document) {
    final payload = <String, Object?>{
      'generator': 'PRIVAGATE Mobile',
      'engine_version': request.engineVersion,
      'compliance': 'Algerian Law 18-07 & 25-11',
      if (request.certId != null) 'cert_id': request.certId,
      'mode': request.mode.apiValue,
      'prompt_preset': request.promptPreset.key,
      'include_compliance_header': request.includeComplianceHeader,
      'protected_text': request.protectedText.trim(),
      'prepared_document': document,
      if (request.includeEntitySummary) 'counts_by_type': request.countsByType,
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Builds a valid, self-contained single-page PDF 1.4 binary in pure Dart.
  static Uint8List _buildMinimalPdf(String body, {required String title}) {
    final sanitizedLines = body
        .split('\n')
        .map((line) => _toPdfAscii(line))
        .where((line) => line.isNotEmpty)
        .take(42)
        .toList();

    final contentBuf = StringBuffer()
      ..writeln('BT')
      ..writeln('/F1 11 Tf')
      ..writeln('48 760 Td')
      ..writeln('15 TL');
    for (final line in sanitizedLines) {
      final escaped = line
          .replaceAll(r'\', r'\\')
          .replaceAll('(', r'\(')
          .replaceAll(')', r'\)');
      contentBuf.writeln('($escaped) Tj T*');
    }
    contentBuf.writeln('ET');
    final streamData = contentBuf.toString();

    final objects = <String>[
      '1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n',
      '2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n',
      '3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] '
          '/Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>\nendobj\n',
      '4 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n',
      '5 0 obj\n<< /Length ${streamData.length} >>\nstream\n$streamData\nendstream\nendobj\n',
    ];

    final out = StringBuffer()..write('%PDF-1.4\n');
    final offsets = <int>[0];
    for (final obj in objects) {
      offsets.add(out.length);
      out.write(obj);
    }
    final xrefStart = out.length;
    out.write('xref\n0 ${objects.length + 1}\n');
    out.write('0000000000 65535 f \n');
    for (var i = 1; i < offsets.length; i++) {
      out.write('${offsets[i].toString().padLeft(10, '0')} 00000 n \n');
    }
    out.write(
      'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
      'startxref\n$xrefStart\n%%EOF\n',
    );
    return Uint8List.fromList(latin1.encode(out.toString()));
  }

  static String _toPdfAscii(String line) {
    final buf = StringBuffer();
    for (final code in line.runes) {
      if (code >= 32 && code <= 126) {
        buf.writeCharCode(code);
      } else if (code == 0x2022) {
        buf.write('-');
      }
    }
    final s = buf.toString().trim();
    return s.isEmpty ? '[RTL / Unicode content preserved in TXT/MD/DOCX]' : s;
  }

  /// Builds a minimal valid OpenXML `.docx` (uncompressed STORE ZIP archive).
  static Uint8List _buildMinimalDocx(String body, {required String title}) {
    final paragraphs = body
        .split('\n')
        .map(
          (line) =>
              '<w:p><w:r><w:t xml:space="preserve">${_xmlEscape(line)}</w:t></w:r></w:p>',
        )
        .join();

    const contentTypes = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
        '</Types>';

    const rels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
        '</Relationships>';

    final documentXml =
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        '<w:body>$paragraphs<w:sectPr/></w:body></w:document>';

    return _buildStoreZip(<String, List<int>>{
      '[Content_Types].xml': utf8.encode(contentTypes),
      '_rels/.rels': utf8.encode(rels),
      'word/document.xml': utf8.encode(documentXml),
    });
  }

  static String _xmlEscape(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');

  static Uint8List _buildStoreZip(Map<String, List<int>> files) {
    final out = BytesBuilder();
    final centralDir = BytesBuilder();
    var offset = 0;

    for (final entry in files.entries) {
      final nameBytes = utf8.encode(entry.key);
      final data = entry.value;
      final crc = _crc32(data);

      final localHeader = ByteData(30);
      localHeader.setUint32(0, 0x04034b50, Endian.little);
      localHeader.setUint16(4, 20, Endian.little);
      localHeader.setUint16(6, 0x0800, Endian.little); // UTF-8 flag
      localHeader.setUint16(8, 0, Endian.little); // STORE
      localHeader.setUint16(10, 0, Endian.little);
      localHeader.setUint16(12, 0x5421, Endian.little);
      localHeader.setUint32(14, crc, Endian.little);
      localHeader.setUint32(18, data.length, Endian.little);
      localHeader.setUint32(22, data.length, Endian.little);
      localHeader.setUint16(26, nameBytes.length, Endian.little);
      localHeader.setUint16(28, 0, Endian.little);

      out.add(localHeader.buffer.asUint8List());
      out.add(nameBytes);
      out.add(data);

      final cdHeader = ByteData(46);
      cdHeader.setUint32(0, 0x02014b50, Endian.little);
      cdHeader.setUint16(4, 20, Endian.little);
      cdHeader.setUint16(6, 20, Endian.little);
      cdHeader.setUint16(8, 0x0800, Endian.little);
      cdHeader.setUint16(10, 0, Endian.little);
      cdHeader.setUint16(12, 0, Endian.little);
      cdHeader.setUint16(14, 0x5421, Endian.little);
      cdHeader.setUint32(16, crc, Endian.little);
      cdHeader.setUint32(20, data.length, Endian.little);
      cdHeader.setUint32(24, data.length, Endian.little);
      cdHeader.setUint16(28, nameBytes.length, Endian.little);
      cdHeader.setUint16(30, 0, Endian.little);
      cdHeader.setUint16(32, 0, Endian.little);
      cdHeader.setUint16(34, 0, Endian.little);
      cdHeader.setUint16(36, 0, Endian.little);
      cdHeader.setUint32(38, 0, Endian.little);
      cdHeader.setUint32(42, offset, Endian.little);

      centralDir.add(cdHeader.buffer.asUint8List());
      centralDir.add(nameBytes);
      offset += 30 + nameBytes.length + data.length;
    }

    final cdBytes = centralDir.toBytes();
    final eocd = ByteData(22);
    eocd.setUint32(0, 0x06054b50, Endian.little);
    eocd.setUint16(4, 0, Endian.little);
    eocd.setUint16(6, 0, Endian.little);
    eocd.setUint16(8, files.length, Endian.little);
    eocd.setUint16(10, files.length, Endian.little);
    eocd.setUint32(12, cdBytes.length, Endian.little);
    eocd.setUint32(16, offset, Endian.little);
    eocd.setUint16(20, 0, Endian.little);

    out.add(cdBytes);
    out.add(eocd.buffer.asUint8List());
    return out.toBytes();
  }

  static int _crc32(List<int> data) {
    var crc = 0xffffffff;
    for (final byte in data) {
      crc ^= byte;
      for (var i = 0; i < 8; i++) {
        crc = (crc & 1) != 0 ? (crc >>> 1) ^ 0xedb88320 : (crc >>> 1);
      }
    }
    return (~crc) & 0xffffffff;
  }
}
