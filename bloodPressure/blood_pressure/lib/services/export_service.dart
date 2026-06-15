import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/blood_pressure_entry.dart';

class ExportService {
  static Future<void> exportToPdf({
    required List<BloodPressureEntry> entries,
    required bool isGerman,
    required DateTime from,
    required DateTime to,
  }) async {
    final doc = pw.Document();
    final font = await PdfGoogleFonts.nunitoRegular();
    final fontBold = await PdfGoogleFonts.nunitoBold();
    final dateFormat = DateFormat('dd.MM.yyyy HH:mm');
    final periodFormat = DateFormat('dd.MM.yyyy');

    final title = isGerman ? 'Blutdruck-Protokoll' : 'Blood Pressure Log';
    final periodLabel = isGerman
        ? 'Zeitraum: ${periodFormat.format(from)} – ${periodFormat.format(to)}'
        : 'Period: ${periodFormat.format(from)} – ${periodFormat.format(to)}';
    final entriesLabel = isGerman
        ? 'Messungen: ${entries.length}'
        : 'Measurements: ${entries.length}';

    double? avgSys, avgDia, avgPul;
    if (entries.isNotEmpty) {
      avgSys = entries.map((e) => e.systolic).reduce((a, b) => a + b) / entries.length;
      avgDia = entries.map((e) => e.diastolic).reduce((a, b) => a + b) / entries.length;
      avgPul = entries.map((e) => e.pulse).reduce((a, b) => a + b) / entries.length;
    }

    final headerColor = PdfColor.fromHex('#1565C0');
    final rowEven = PdfColor.fromHex('#EEF2FF');

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(title,
                    style: pw.TextStyle(
                        font: fontBold, fontSize: 22, color: headerColor)),
                pw.Text(
                  DateFormat('dd.MM.yyyy').format(DateTime.now()),
                  style: pw.TextStyle(font: font, fontSize: 11, color: PdfColors.grey600),
                ),
              ],
            ),
            pw.SizedBox(height: 4),
            pw.Text(periodLabel,
                style: pw.TextStyle(font: font, fontSize: 12, color: PdfColors.grey700)),
            pw.Text(entriesLabel,
                style: pw.TextStyle(font: font, fontSize: 12, color: PdfColors.grey700)),
            if (avgSys != null) ...[
              pw.SizedBox(height: 8),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: rowEven,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                  children: [
                    _avgCell(
                      isGerman ? 'Ø Systole' : 'Avg Systolic',
                      '${avgSys.round()} mmHg',
                      fontBold,
                      font,
                    ),
                    _avgCell(
                      isGerman ? 'Ø Diastole' : 'Avg Diastolic',
                      '${avgDia!.round()} mmHg',
                      fontBold,
                      font,
                    ),
                    _avgCell(
                      isGerman ? 'Ø Puls' : 'Avg Pulse',
                      '${avgPul!.round()} bpm',
                      fontBold,
                      font,
                    ),
                  ],
                ),
              ),
            ],
            pw.SizedBox(height: 12),
            pw.Divider(color: headerColor, thickness: 1),
            pw.SizedBox(height: 4),
          ],
        ),
        build: (ctx) => [
          pw.TableHelper.fromTextArray(
            headers: isGerman
                ? ['Datum & Uhrzeit', 'Systole', 'Diastole', 'Puls', 'Kategorie', 'Notiz']
                : ['Date & Time', 'Systolic', 'Diastolic', 'Pulse', 'Category', 'Note'],
            data: entries.map((e) => [
              dateFormat.format(e.measuredAt),
              '${e.systolic} mmHg',
              '${e.diastolic} mmHg',
              '${e.pulse} bpm',
              e.category.label(isGerman),
              e.note ?? '',
            ]).toList(),
            headerStyle: pw.TextStyle(font: fontBold, fontSize: 10, color: PdfColors.white),
            headerDecoration: pw.BoxDecoration(color: headerColor),
            cellStyle: pw.TextStyle(font: font, fontSize: 10),
            rowDecoration: pw.BoxDecoration(color: PdfColors.white),
            oddRowDecoration: pw.BoxDecoration(color: rowEven),
            border: null,
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          ),
        ],
        footer: (ctx) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              isGerman ? 'Erstellt mit BlutdruckTracker' : 'Created with BloodPressure Tracker',
              style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey500),
            ),
            pw.Text(
              '${ctx.pageNumber} / ${ctx.pagesCount}',
              style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey500),
            ),
          ],
        ),
      ),
    );

    await Printing.sharePdf(
      bytes: await doc.save(),
      filename: 'blutdruck_${DateFormat('yyyy-MM-dd').format(DateTime.now())}.pdf',
    );
  }

  static pw.Widget _avgCell(String label, String value, pw.Font bold, pw.Font regular) {
    return pw.Column(
      children: [
        pw.Text(label, style: pw.TextStyle(font: regular, fontSize: 9, color: PdfColors.grey600)),
        pw.SizedBox(height: 2),
        pw.Text(value, style: pw.TextStyle(font: bold, fontSize: 14, color: PdfColor.fromHex('#1565C0'))),
      ],
    );
  }
}
