import 'dart:io';
import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'package:file_selector/file_selector.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ReporteExporter {
  static String _fmtFecha(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static Future<String?> _guardarConDialogo({
    required String nombreSugerido,
    required String descripcionFiltro,
    required List<String> extensiones,
    required Uint8List bytes,
  }) async {
    final XTypeGroup tipoArchivo = XTypeGroup(
      label: descripcionFiltro,
      extensions: extensiones,
    );

    final FileSaveLocation? ubicacion = await getSaveLocation(
      suggestedName: nombreSugerido,
      acceptedTypeGroups: [tipoArchivo],
    );

    if (ubicacion == null) return null;

    String rutaFinal = ubicacion.path;
    final extPrincipal = '.${extensiones.first}';
    if (!rutaFinal.toLowerCase().endsWith(extPrincipal)) {
      rutaFinal = '$rutaFinal$extPrincipal';
    }

    final archivo = File(rutaFinal);
    await archivo.writeAsBytes(bytes, flush: true);
    return rutaFinal;
  }

  static Future<String?> exportarExcel({
    required List<Map<String, dynamic>> movimientos,
    required DateTime fechaInicio,
    required DateTime fechaFin,
    required double totalPagos,
    required double totalVentas,
    required double totalGeneral,
  }) async {
    final excel = Excel.createExcel();
    const String nombreHoja = 'Corte_Gimnasio';
    final Sheet hoja = excel[nombreHoja];

    if (excel.sheets.containsKey('Sheet1')) {
      excel.delete('Sheet1');
    }

    final encabezados = [
      'Fecha',
      'Tipo',
      'Referencia',
      'Metodo_Pago',
      'Monto',
    ];

    for (var col = 0; col < encabezados.length; col++) {
      hoja
          .cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0))
          .value = TextCellValue(encabezados[col]);
    }

    for (var i = 0; i < movimientos.length; i++) {
      final fila = i + 1;
      final m = movimientos[i];

      hoja
          .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: fila))
          .value = TextCellValue(_fmtFecha(m['fecha'] as DateTime));

      hoja
          .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: fila))
          .value = TextCellValue(m['tipo'].toString());

      hoja
          .cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: fila))
          .value = TextCellValue(m['referencia'].toString());

      hoja
          .cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: fila))
          .value = TextCellValue(m['metodo'].toString());

      hoja
          .cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: fila))
          .value = DoubleCellValue((m['monto'] as num).toDouble());
    }

    final filaResumen = movimientos.length + 2;

    hoja
        .cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: filaResumen))
        .value = TextCellValue('Total Pagos');
    hoja
        .cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: filaResumen))
        .value = DoubleCellValue(totalPagos);

    hoja
        .cell(
          CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: filaResumen + 1),
        )
        .value = TextCellValue('Total Ventas');
    hoja
        .cell(
          CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: filaResumen + 1),
        )
        .value = DoubleCellValue(totalVentas);

    hoja
        .cell(
          CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: filaResumen + 2),
        )
        .value = TextCellValue('Total General');
    hoja
        .cell(
          CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: filaResumen + 2),
        )
        .value = DoubleCellValue(totalGeneral);

    final List<int>? codificado = excel.encode();
    if (codificado == null || codificado.isEmpty) {
      throw Exception('No se pudieron codificar los bytes del archivo Excel.');
    }

    final nombreArchivo =
        'corte_gimnasio_${_fmtFecha(fechaInicio)}_a_${_fmtFecha(fechaFin)}.xlsx';

    return _guardarConDialogo(
      nombreSugerido: nombreArchivo,
      descripcionFiltro: 'Excel Workbook',
      extensiones: ['xlsx'],
      bytes: Uint8List.fromList(codificado),
    );
  }

  static Future<String?> exportarPdf({
    required List<Map<String, dynamic>> movimientos,
    required DateTime fechaInicio,
    required DateTime fechaFin,
    required double totalPagos,
    required double totalVentas,
    required double totalGeneral,
  }) async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Text(
            'Reporte de Corte - GIMNASIO',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Periodo: ${_fmtFecha(fechaInicio)} al ${_fmtFecha(fechaFin)}',
            style: const pw.TextStyle(fontSize: 11),
          ),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: ['Fecha', 'Tipo', 'Referencia', 'Método', 'Monto'],
            data: movimientos.map((m) {
              return [
                _fmtFecha(m['fecha'] as DateTime),
                m['tipo'].toString(),
                m['referencia'].toString(),
                m['metodo'].toString(),
                '\$${(m['monto'] as num).toDouble().toStringAsFixed(2)}',
              ];
            }).toList(),
            cellAlignment: pw.Alignment.centerLeft,
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.grey300,
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'Membresías (Pagos): \$${totalPagos.toStringAsFixed(2)}',
                ),
                pw.Text('Tienda (Ventas): \$${totalVentas.toStringAsFixed(2)}'),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Total del Corte: \$${totalGeneral.toStringAsFixed(2)}',
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final Uint8List bytesPdf = await doc.save();
    final nombreArchivo =
        'corte_gimnasio_${_fmtFecha(fechaInicio)}_a_${_fmtFecha(fechaFin)}.pdf';

    return _guardarConDialogo(
      nombreSugerido: nombreArchivo,
      descripcionFiltro: 'PDF Document',
      extensiones: ['pdf'],
      bytes: bytesPdf,
    );
  }
}