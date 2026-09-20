import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfReportHelper {
  // 1. PDF'i dinamik verilerle ve Türkçe fontla oluşturan ana motor
  static Future<pw.Document> _buildPdfDocument({
    required String vehicleModel,
    required String vin,
    required List<Map<String, String>> dtcCodes,
  }) async {
    final pdf = pw.Document();

    // TÜRKÇE KARAKTER DESTEĞİ İÇİN GOOGLE FONTLARINI ÇEKİYORUZ
    final fontRegular = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(
          base: fontRegular,
          bold: fontBold,
        ),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('RIDEBASE MOTO-DIAG', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
                    pw.Text('Ekspertiz & Arıza Raporu', style: const pw.TextStyle(fontSize: 16, color: PdfColors.grey700)),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              pw.Text('Araç Bilgileri', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Divider(),
              pw.Text('Model: $vehicleModel'),
              pw.Text('Şasi Numarası (VIN): $vin'),
              pw.Text('Tarih: ${DateTime.now().toString().split('.')[0]}'),
              pw.SizedBox(height: 30),

              pw.Text('Tespit Edilen Arıza Kodları (DTC)', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Divider(),
              pw.SizedBox(height: 10),

              if (dtcCodes.isEmpty)
                pw.Text('Sistem temiz. Herhangi bir arıza kaydı bulunamadı.', style: const pw.TextStyle(fontSize: 14, color: PdfColors.green700))
              else
                pw.ListView.builder(
                  itemCount: dtcCodes.length,
                  itemBuilder: (context, index) {
                    final error = dtcCodes[index];
                    return pw.Container(
                      margin: const pw.EdgeInsets.only(bottom: 10),
                      padding: const pw.EdgeInsets.all(10),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: PdfColors.grey400),
                        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text("${error['code']} - ${error['title']}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                          pw.SizedBox(height: 5),
                          pw.Text(error['description'] ?? "", style: const pw.TextStyle(fontSize: 12)),
                        ],
                      ),
                    );
                  },
                ),

              pw.Spacer(),
              pw.Divider(),
              pw.Center(
                child: pw.Text(
                  'Bu rapor Ridebase Moto-Diag sistemi tarafından otomatik üretilmiştir.',
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
                ),
              ),
            ],
          );
        },
      ),
    );
    return pdf;
  }

  // 2. PAYLAŞMA METODU
  static Future<void> shareReport({
    required String vehicleModel,
    required String vin,
    required List<Map<String, String>> dtcCodes,
  }) async {
    final pdf = await _buildPdfDocument(vehicleModel: vehicleModel, vin: vin, dtcCodes: dtcCodes);
    await Printing.sharePdf(bytes: await pdf.save(), filename: 'ridebase_ariza_raporu.pdf');
  }

  // 3. İNDİRME/KAYDETME METODU
  static Future<String> saveReportLocally({
    required String vehicleModel,
    required String vin,
    required List<Map<String, String>> dtcCodes,
  }) async {
    final pdf = await _buildPdfDocument(vehicleModel: vehicleModel, vin: vin, dtcCodes: dtcCodes);
    final bytes = await pdf.save();

    // Cihazın uygulama dokümanlar klasörünü buluyoruz
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/ridebase_ariza_raporu_${DateTime.now().millisecondsSinceEpoch}.pdf');

    await file.writeAsBytes(bytes);
    return file.path; // Dosyanın kaydedildiği yolu döndürüyoruz ki UI'da gösterebilelim
  }
}