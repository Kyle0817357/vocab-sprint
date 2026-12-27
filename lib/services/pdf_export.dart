import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/constants.dart';
import '../data/models.dart';

enum DictationDirection { englishToChinese, chineseToEnglish }

class PdfExportService {
  pw.Font? _font;

  Future<pw.Font> _cjkFont() async {
    if (_font != null) return _font!;
    final data = await rootBundle.load('assets/fonts/NotoSansSC-Regular.ttf');
    _font = pw.Font.ttf(data);
    return _font!;
  }

  Future<Uint8List> buildWordStrips(List<VocabWord> words, {String title = 'Word strips'}) {
    return buildAntiForgettingStrips(words, title: title);
  }

  Future<Uint8List> buildDictationSheet(
    List<VocabWord> words, {
    String title = 'English-to-Chinese dictation',
    DictationDirection direction = DictationDirection.englishToChinese,
    DateTime? date,
    bool includeAnswerKey = true,
  }) async {
    final font = await _cjkFont();
    final sheetWords = words.take(84).toList();
    final doc = pw.Document();
    final day = date ?? DateTime.now();
    final dateLabel =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    final promptLabel = direction == DictationDirection.englishToChinese
        ? '英译汉：根据英文写出中文'
        : '汉译英：根据中文写出英文';

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(28, 24, 28, 24),
        theme: pw.ThemeData.withFont(base: font, bold: font),
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(title, style: pw.TextStyle(font: font, fontSize: 16)),
            pw.SizedBox(height: 6),
            pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Text(
                    '日期：$dateLabel    姓名：____________',
                    style: pw.TextStyle(font: font, fontSize: 10),
                  ),
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey700, width: 0.8),
                  ),
                  child: pw.Text(
                    '得分  ____ / ${sheetWords.length}',
                    style: pw.TextStyle(font: font, fontSize: 10),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              promptLabel,
              style: pw.TextStyle(font: font, fontSize: 10, color: PdfColors.grey700),
            ),
            pw.SizedBox(height: 8),
          ],
        ),
        build: (context) => [
          _twoColumnDictation(sheetWords, font, direction),
        ],
      ),
    );

    if (includeAnswerKey) {
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(28, 24, 28, 24),
          theme: pw.ThemeData.withFont(base: font, bold: font),
          header: (context) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 10),
            child: pw.Text(
              '$title  ·  参考答案',
              style: pw.TextStyle(font: font, fontSize: 16),
            ),
          ),
          build: (context) => [
            _twoColumnAnswerKey(sheetWords, font),
          ],
        ),
      );
    }
    return doc.save();
  }

  pw.Widget _twoColumnDictation(
    List<VocabWord> words,
    pw.Font font,
    DictationDirection direction,
  ) {
    final rows = (words.length / 2).ceil();
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey500, width: 0.4),
      columnWidths: const {
        0: pw.FlexColumnWidth(),
        1: pw.FlexColumnWidth(),
      },
      children: [
        for (var r = 0; r < rows; r++)
          pw.TableRow(
            children: [
              _dictationCell(
                r < words.length ? words[r] : null,
                r + 1,
                font,
                direction,
              ),
              _dictationCell(
                r + rows < words.length ? words[r + rows] : null,
                r + rows + 1,
                font,
                direction,
              ),
            ],
          ),
      ],
    );
  }

  pw.Widget _dictationCell(
    VocabWord? word,
    int number,
    pw.Font font,
    DictationDirection direction,
  ) {
    if (word == null) {
      return pw.SizedBox(height: 26);
    }
    final prompt = direction == DictationDirection.englishToChinese
        ? word.english
        : word.chinese;
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: pw.Row(
        children: [
          pw.Container(
            width: 10,
            height: 10,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey700, width: 0.7),
            ),
          ),
          pw.SizedBox(width: 4),
          pw.SizedBox(
            width: 18,
            child: pw.Text(
              '$number',
              style: pw.TextStyle(font: font, fontSize: 8, color: PdfColors.grey700),
            ),
          ),
          pw.Expanded(
            flex: 3,
            child: pw.Text(prompt, style: pw.TextStyle(font: font, fontSize: 10)),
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

  pw.Widget _twoColumnAnswerKey(List<VocabWord> words, pw.Font font) {
    final rows = (words.length / 2).ceil();
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey500, width: 0.4),
      columnWidths: const {
        0: pw.FlexColumnWidth(),
        1: pw.FlexColumnWidth(),
      },
      children: [
        for (var r = 0; r < rows; r++)
          pw.TableRow(
            children: [
              _answerCell(r < words.length ? words[r] : null, r + 1, font),
              _answerCell(
                r + rows < words.length ? words[r + rows] : null,
                r + rows + 1,
                font,
              ),
            ],
          ),
      ],
    );
  }

  pw.Widget _answerCell(VocabWord? word, int number, pw.Font font) {
    if (word == null) return pw.SizedBox(height: 22);
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: pw.Text(
        '$number. ${word.english}  ${word.phonetic ?? ''}  ${word.chinese}',
        style: pw.TextStyle(font: font, fontSize: 9),
      ),
    );
  }

  Future<Uint8List> buildAntiForgettingStrips(
    List<VocabWord> words, {
    String title = 'Anti-forgetting strips',
  }) async {
    final font = await _cjkFont();
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        theme: pw.ThemeData.withFont(base: font, bold: font),
        header: (context) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 10),
          child: pw.Text(title, style: pw.TextStyle(font: font, fontSize: 16)),
        ),
        build: (context) {
          final groups = <List<VocabWord>>[];
          for (var i = 0; i < words.length; i += VocabStructure.groupSize) {
            final end = (i + VocabStructure.groupSize).clamp(0, words.length);
            groups.add(words.sublist(i, end));
          }
          return [
            pw.Text(
              '沿虚线剪开。每张卡片 7 词，右侧勾选抗遗忘复习节点。',
              style: pw.TextStyle(font: font, fontSize: 10, color: PdfColors.grey700),
            ),
            pw.SizedBox(height: 10),
            for (var i = 0; i < groups.length; i++)
              _groupCard(groups[i], i + 1, font),
          ];
        },
      ),
    );
    return doc.save();
  }

  pw.Widget _groupCard(List<VocabWord> words, int groupNumber, pw.Font font) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 10),
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey700, style: pw.BorderStyle.dashed),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            '第 $groupNumber 组  ·  7 词抗遗忘条',
            style: pw.TextStyle(font: font, fontSize: 11),
          ),
          pw.SizedBox(height: 6),
          for (final word in words) _stripRow(word, font),
        ],
      ),
    );
  }

  pw.Widget _stripRow(VocabWord word, pw.Font font) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 4),
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400, width: 0.4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            children: [
              pw.Expanded(
                flex: 3,
                child: pw.Text(word.english, style: pw.TextStyle(font: font, fontSize: 11)),
              ),
              pw.Expanded(
                flex: 3,
                child: pw.Text(
                  word.phonetic ?? '',
                  style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey700),
                ),
              ),
              pw.Expanded(
                flex: 3,
                child: pw.Text(word.chinese, style: pw.TextStyle(font: font, fontSize: 11)),
              ),
            ],
          ),
          pw.SizedBox(height: 3),
          pw.Wrap(
            spacing: 8,
            runSpacing: 2,
            children: [
              for (final label in ReviewIntervals.labels)
                pw.Row(
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    pw.Container(
                      width: 8,
                      height: 8,
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: PdfColors.grey700, width: 0.6),
                      ),
                    ),
                    pw.SizedBox(width: 2),
                    pw.Text(label, style: pw.TextStyle(font: font, fontSize: 8)),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
