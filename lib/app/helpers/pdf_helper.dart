import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../models/milk_entry_model.dart';
import '../models/month_model.dart';
import 'date_helper.dart';

class PdfHelper {
  static Future<void> exportMonthlyReport(
    MonthModel month,
    List<MilkEntry> entries,
  ) async {
    final pdf = pw.Document();
    final monthName = DateHelper.formatMonthYear(month.year, month.month);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              'Doodh-Khata — $monthName',
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: ['Date', 'Liters', 'Price/L (Rs)', 'Total (Rs)'],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.indigo100),
            cellAlignment: pw.Alignment.centerLeft,
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            data: entries.map((e) {
              return [
                DateHelper.formatDate(e.date),
                e.liters.toStringAsFixed(1),
                e.pricePerLiter.toStringAsFixed(2),
                e.total.toStringAsFixed(2),
              ];
            }).toList(),
          ),
          pw.Divider(),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Total',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
              ),
              pw.Text(
                '${month.totalLiters.toStringAsFixed(1)} L',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(''),
              pw.Text(
                'Rs ${month.totalAmount.toStringAsFixed(2)}',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );

    final bytes = await pdf.save();
    await _sharePdf(bytes, 'doodh_khata_${monthName.replaceAll(' ', '_')}.pdf');
  }

  static Future<void> _sharePdf(Uint8List bytes, String filename) async {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$filename');
    await file.writeAsBytes(bytes);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/pdf')],
      subject: 'Doodh-Khata Monthly Report',
    );
  }
}
