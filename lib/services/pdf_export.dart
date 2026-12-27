import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/models.dart';

class PdfExportService {
  pw.Font? _font;

  Future<pw.Font> _cjkFont() async {
    if (_font != null) return _font!;
    final data = await rootBundle.load('assets/fonts/NotoSansSC-Regular.ttf');
    _font = pw.Font.ttf(data);
    return _font!;
  }

  Future<Uint8List> buildWordStrips(List<VocabWord> words, {String title = 'Word strips'}) async {
    final font = await _cjkFont();
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        theme: pw.ThemeData.withFont(base: font, bold: font),
        header: (context) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 12),
          child: pw.Text(
            title,
            style: pw.TextStyle(font: font, fontSize: 16),
          ),
        ),
        build: (context) => [
          pw.Text(
            'Cut along the dashed lines. English on the left, Chinese on the right.',
            style: pw.TextStyle(font: font, fontSize: 10, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 10),
          for (final word in words) _stripRow(word, font),
        ],
      ),
    );
    return doc.save();
  }

  pw.Widget _stripRow(VocabWord word, pw.Font font) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 6),
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey600, style: pw.BorderStyle.dashed),
      ),
      child: pw.Row(
        children: [
          pw.Expanded(
            child: pw.Text(
              word.english,
              style: pw.TextStyle(font: font, fontSize: 14),
            ),
          ),
          pw.Container(width: 1, height: 18, color: PdfColors.grey400),
          pw.SizedBox(width: 10),
          pw.Expanded(
            child: pw.Text(
              word.chinese,
              style: pw.TextStyle(font: font, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Future<Uint8List> buildDictationSheet(
    List<VocabWord> words, {
    String title = 'English-to-Chinese dictation',
  }) async {
    final font = await _cjkFont();
    final sheetWords = words.take(84).toList();
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        theme: pw.ThemeData.withFont(base: font, bold: font),
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(title, style: pw.TextStyle(font: font, fontSize: 16)),
            pw.SizedBox(height: 4),
            pw.Text(
              'Write the Chinese meaning next to each English word.  ${sheetWords.length} words',
              style: pw.TextStyle(font: font, fontSize: 10, color: PdfColors.grey700),
            ),
            pw.SizedBox(height: 8),
          ],
        ),
        build: (context) {
          const columns = 3;
          final rows = (sheetWords.length / columns).ceil();
          return [
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey500, width: 0.4),
              columnWidths: {
                for (var i = 0; i < columns; i++) i: const pw.FlexColumnWidth(),
              },
              children: [
                for (var r = 0; r < rows; r++)
                  pw.TableRow(
                    children: [
                      for (var c = 0; c < columns; c++)
                        _dictationCell(
                          r + c * rows < sheetWords.length
                              ? sheetWords[r + c * rows]
                              : null,
                          r + c * rows + 1,
                          font,
                        ),
                    ],
                  ),
              ],
            ),
          ];
        },
      ),
    );
    return doc.save();
  }

  pw.Widget _dictationCell(VocabWord? word, int number, pw.Font font) {
    if (word == null) {
      return pw.SizedBox(height: 28);
    }
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 18,
            child: pw.Text(
              '$number',
              style: pw.TextStyle(font: font, fontSize: 8, color: PdfColors.grey700),
            ),
          ),
          pw.Expanded(
            flex: 3,
            child: pw.Text(word.english, style: pw.TextStyle(font: font, fontSize: 10)),
          ),
          pw.Expanded(
            flex: 3,
            child: pw.Container(
              height: 14,
              decoration: const pw.BoxDecoration(
                border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey600, width: 0.6)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
