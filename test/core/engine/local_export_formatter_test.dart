import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:privagate_mobile/core/engine/local_export_formatter.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';

void main() {
  LocalExportRequest makeRequest(ExportFormat format) => LocalExportRequest(
        protectedText: 'Transfer from [PERSON_1] ([RIB_1]) for 450,000 DZD.',
        format: format,
        filename: 'PRIVAGATE_Test',
        mode: ProtectionMode.financial,
        countsByType: const {'PERSON': 1, 'RIB': 1},
        includeComplianceHeader: true,
        includeEntitySummary: true,
        promptPreset: AiPromptPreset.financialAnalysis,
        certId: 'CERT-LOCAL-ABCD',
      );

  group('LocalExportFormatter', () {
    test('formats TXT, MD, and JSON with compliance stamp and prompt wrapper',
        () {
      final txt = LocalExportFormatter.formatSync(makeRequest(ExportFormat.txt));
      expect(txt.fullFilename, 'PRIVAGATE_Test.txt');
      expect(txt.previewText, contains('Protected by PRIVAGATE'));
      expect(txt.previewText, contains('Analyze this anonymized Algerian'));
      expect(txt.previewText, contains('Masked Entities (Zero-PII): PERSON: 1, RIB: 1'));
      expect(txt.sha256Hash.length, 64);

      final md = LocalExportFormatter.formatSync(makeRequest(ExportFormat.md));
      expect(md.previewText, contains('# PRIVAGATE_Test'));
      expect(md.previewText, contains('| `RIB` | 1 |'));

      final jsonOut =
          LocalExportFormatter.formatSync(makeRequest(ExportFormat.json));
      final decoded =
          jsonDecode(utf8.decode(jsonOut.bytes)) as Map<String, dynamic>;
      expect(decoded['cert_id'], 'CERT-LOCAL-ABCD');
      expect(decoded['mode'], 'financial');
    });

    test('builds valid pure-Dart PDF and DOCX binaries offline', () {
      final pdf = LocalExportFormatter.formatSync(makeRequest(ExportFormat.pdf));
      final pdfText = latin1.decode(pdf.bytes);
      expect(pdfText, startsWith('%PDF-1.4'));
      expect(pdfText.trimRight(), endsWith('%%EOF'));

      final docx =
          LocalExportFormatter.formatSync(makeRequest(ExportFormat.docx));
      expect(docx.bytes[0], 0x50); // 'P'
      expect(docx.bytes[1], 0x4b); // 'K' (ZIP header)
      expect(docx.fullFilename, 'PRIVAGATE_Test.docx');
    });
  });
}
