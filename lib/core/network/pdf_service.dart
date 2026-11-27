import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Generación local de informes PDF: no depende de una API propia externa.
class PdfService {
  static Future<Uint8List> generarPdf({
    required String titulo,
    required List<String> lineas,
  }) async {
    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(level: 0, child: pw.Text('TourInvest · $titulo')),
          pw.Text('Generado: ${DateTime.now().toLocal()}'),
          pw.SizedBox(height: 16),
          ...lineas.map(
            (linea) => pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 6),
              child: pw.Text(linea),
            ),
          ),
        ],
      ),
    );
    return document.save();
  }

  static Future<void> imprimirPdf(Uint8List bytes, {required String titulo}) =>
      Printing.layoutPdf(name: '$titulo.pdf', onLayout: (_) async => bytes);
}
