import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Generación local de informes PDF: no depende de una API propia externa.
class PdfService {
  static final _azul = PdfColor.fromInt(0xFF1E3A5F);
  static final _dorado = PdfColor.fromInt(0xFFC09A3A);
  static final _gris = PdfColor.fromInt(0xFF5B6770);
  static final _filaAlterna = PdfColor.fromInt(0xFFF2F5F9);

  static pw.ThemeData? _tema;
  static pw.MemoryImage? _logo;

  static Future<void> _cargarRecursos() async {
    if (_tema != null && _logo != null) return;
    final regular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
    );
    _tema = pw.ThemeData.withFont(base: regular, bold: bold);
    final logo = await rootBundle.load('assets/imgs/tourinvest.png');
    _logo = pw.MemoryImage(logo.buffer.asUint8List());
  }

  static Future<Uint8List> generarPdf({
    required String titulo,
    required List<String> lineas,
  }) async {
    await _cargarRecursos();
    final document = pw.Document(
      title: titulo,
      author: 'TourInvest',
      creator: 'TourInvest',
    );
    document.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(40, 36, 40, 40),
          theme: _tema,
        ),
        header: (context) => context.pageNumber == 1
            ? pw.SizedBox()
            : _cabeceraCompacta(titulo),
        footer: _pie,
        build: (context) => [
          _banner(titulo),
          pw.SizedBox(height: 10),
          ..._contenido(lineas),
        ],
      ),
    );
    return document.save();
  }

  static String _fecha(DateTime d) {
    String dos(int n) => n.toString().padLeft(2, '0');
    return '${dos(d.day)}/${dos(d.month)}/${d.year} ${dos(d.hour)}:${dos(d.minute)}';
  }

  static pw.Widget _banner(String titulo) => pw.Container(
    padding: const pw.EdgeInsets.all(16),
    decoration: pw.BoxDecoration(
      color: _azul,
      borderRadius: pw.BorderRadius.circular(10),
    ),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Container(
          width: 58,
          height: 58,
          padding: const pw.EdgeInsets.all(6),
          decoration: const pw.BoxDecoration(
            color: PdfColors.white,
            shape: pw.BoxShape.circle,
          ),
          child: pw.Image(_logo!, fit: pw.BoxFit.contain),
        ),
        pw.SizedBox(width: 14),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'TourInvest',
                style: pw.TextStyle(
                  color: _dorado,
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                titulo,
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        pw.Text(
          'Generado\n${_fecha(DateTime.now())}',
          textAlign: pw.TextAlign.right,
          style: const pw.TextStyle(color: PdfColors.white, fontSize: 9),
        ),
      ],
    ),
  );

  static pw.Widget _cabeceraCompacta(String titulo) => pw.Container(
    margin: const pw.EdgeInsets.only(bottom: 12),
    padding: const pw.EdgeInsets.only(bottom: 6),
    decoration: pw.BoxDecoration(
      border: pw.Border(bottom: pw.BorderSide(color: _dorado, width: 1)),
    ),
    child: pw.Row(
      children: [
        pw.Image(_logo!, width: 18, height: 18),
        pw.SizedBox(width: 8),
        pw.Text(
          'TourInvest · $titulo',
          style: pw.TextStyle(
            color: _azul,
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    ),
  );

  static pw.Widget _pie(pw.Context context) => pw.Container(
    margin: const pw.EdgeInsets.only(top: 12),
    padding: const pw.EdgeInsets.only(top: 6),
    decoration: pw.BoxDecoration(
      border: pw.Border(top: pw.BorderSide(color: _gris, width: .5)),
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          'TourInvest · Documento generado automáticamente',
          style: pw.TextStyle(color: _gris, fontSize: 8),
        ),
        pw.Text(
          'Página ${context.pageNumber} de ${context.pagesCount}',
          style: pw.TextStyle(color: _gris, fontSize: 8),
        ),
      ],
    ),
  );

  static List<pw.Widget> _contenido(List<String> lineas) {
    final widgets = <pw.Widget>[];
    var fila = 0;
    for (final linea in lineas) {
      final texto = linea.trim();
      if (texto.isEmpty) continue;
      if (texto.endsWith(':')) {
        widgets.add(_seccion(texto.substring(0, texto.length - 1)));
        fila = 0;
        continue;
      }
      final partes = texto.split(' · ');
      if (partes.length > 1) {
        widgets.add(_fila(partes, fila++));
        continue;
      }
      final i = texto.indexOf(':');
      if (i > 0 && i <= 40) {
        widgets.add(_dato(texto.substring(0, i), texto.substring(i + 1)));
        continue;
      }
      widgets.add(_fila([texto], fila++));
    }
    if (widgets.isEmpty) widgets.add(pw.Text('Sin datos para mostrar.'));
    return widgets;
  }

  static pw.Widget _seccion(String titulo) => pw.Container(
    width: double.infinity,
    margin: const pw.EdgeInsets.only(top: 16, bottom: 8),
    padding: const pw.EdgeInsets.only(bottom: 4),
    decoration: pw.BoxDecoration(
      border: pw.Border(bottom: pw.BorderSide(color: _dorado, width: 1.5)),
    ),
    child: pw.Text(
      titulo,
      style: pw.TextStyle(
        color: _azul,
        fontSize: 13,
        fontWeight: pw.FontWeight.bold,
      ),
    ),
  );

  static pw.Widget _dato(String etiqueta, String valor) => pw.Container(
    margin: const pw.EdgeInsets.only(bottom: 6),
    padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: pw.BoxDecoration(
      color: _filaAlterna,
      borderRadius: pw.BorderRadius.circular(6),
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(etiqueta, style: pw.TextStyle(color: _gris, fontSize: 10.5)),
        pw.Text(
          valor.trim(),
          style: pw.TextStyle(
            color: _azul,
            fontSize: 11,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    ),
  );

  static pw.Widget _fila(List<String> partes, int indice) => pw.Container(
    padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    color: indice.isEven ? _filaAlterna : null,
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < partes.length; i++)
          pw.Expanded(
            flex: i == 0 ? 3 : 2,
            child: pw.Text(
              partes[i],
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: i == 0 ? pw.FontWeight.bold : pw.FontWeight.normal,
              ),
            ),
          ),
      ],
    ),
  );

  static Future<void> imprimirPdf(Uint8List bytes, {required String titulo}) =>
      Printing.layoutPdf(name: '$titulo.pdf', onLayout: (_) async => bytes);
}
