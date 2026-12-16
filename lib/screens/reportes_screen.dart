import 'package:flutter/material.dart';
import '../services/reporte_exporter.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  DateTime _fechaInicio = DateTime(2026, 12, 1);
  DateTime _fechaFin = DateTime(2026, 12, 31);
  String _tipoFiltro = 'Todos';
  String _metodoFiltro = 'Todos';
  bool _exportando = false;

  // Registros consolidados de ejemplo (Pagos y Ventas)
  final List<Map<String, dynamic>> _movimientos = [
    {
      'fecha': DateTime(2026, 12, 2),
      'tipo': 'Pago Membresía',
      'referencia': 'PAG-001 • Carlos Mendoza',
      'metodo': 'Efectivo',
      'monto': 450.00,
    },
    {
      'fecha': DateTime(2026, 12, 5),
      'tipo': 'Venta Tienda',
      'referencia': 'VTA-1001',
      'metodo': 'Tarjeta',
      'monto': 125.00,
    },
    {
      'fecha': DateTime(2026, 12, 10),
      'tipo': 'Pago Membresía',
      'referencia': 'PAG-002 • Andrea López',
      'metodo': 'Transferencia',
      'monto': 1200.00,
    },
    {
      'fecha': DateTime(2026, 12, 12),
      'tipo': 'Venta Tienda',
      'referencia': 'VTA-1002',
      'metodo': 'Efectivo',
      'monto': 68.00,
    },
    {
      'fecha': DateTime(2026, 12, 15),
      'tipo': 'Pago Membresía',
      'referencia': 'PAG-003 • Valeria Castillo',
      'metodo': 'Efectivo',
      'monto': 450.00,
    },
  ];

  String _fmtFecha(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  DateTime _soloDia(DateTime d) => DateTime(d.year, d.month, d.day);

  List<Map<String, dynamic>> get _filtrados {
    final inicio = _soloDia(_fechaInicio);
    final fin = _soloDia(_fechaFin);

    return _movimientos.where((m) {
      final f = _soloDia(m['fecha'] as DateTime);
      final enRango = !f.isBefore(inicio) && !f.isAfter(fin);
      final cumpleTipo = _tipoFiltro == 'Todos' || m['tipo'] == _tipoFiltro;
      final cumpleMetodo =
          _metodoFiltro == 'Todos' || m['metodo'] == _metodoFiltro;
      return enRango && cumpleTipo && cumpleMetodo;
    }).toList();
  }

  double get _totalPagos {
    return _filtrados
        .where((m) => m['tipo'] == 'Pago Membresía')
        .fold(0.0, (acc, m) => acc + (m['monto'] as double));
  }

  double get _totalVentas {
    return _filtrados
        .where((m) => m['tipo'] == 'Venta Tienda')
        .fold(0.0, (acc, m) => acc + (m['monto'] as double));
  }

  double get _totalGeneral => _totalPagos + _totalVentas;

  Future<void> _seleccionarFecha({required bool esInicio}) async {
    final inicial = esInicio ? _fechaInicio : _fechaFin;
    final elegida = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime(2030, 12, 31),
    );
    if (elegida == null) return;

    setState(() {
      if (esInicio) {
        _fechaInicio = elegida;
        if (_fechaFin.isBefore(_fechaInicio)) {
          _fechaFin = _fechaInicio;
        }
      } else {
        _fechaFin = elegida;
        if (_fechaInicio.isAfter(_fechaFin)) {
          _fechaInicio = _fechaFin;
        }
      }
    });
  }

  Future<void> _exportarExcel() async {
    if (_filtrados.isEmpty || _exportando) return;
    setState(() => _exportando = true);

    try {
      final ruta = await ReporteExporter.exportarExcel(
        movimientos: _filtrados,
        fechaInicio: _fechaInicio,
        fechaFin: _fechaFin,
        totalPagos: _totalPagos,
        totalVentas: _totalVentas,
        totalGeneral: _totalGeneral,
      );

      if (!mounted || ruta == null) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.teal.shade700,
          content: Text('Excel guardado en: $ruta'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text('Error al exportar Excel: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _exportando = false);
    }
  }

  Future<void> _exportarPdf() async {
    if (_filtrados.isEmpty || _exportando) return;
    setState(() => _exportando = true);

    try {
      final ruta = await ReporteExporter.exportarPdf(
        movimientos: _filtrados,
        fechaInicio: _fechaInicio,
        fechaFin: _fechaFin,
        totalPagos: _totalPagos,
        totalVentas: _totalVentas,
        totalGeneral: _totalGeneral,
      );

      if (!mounted || ruta == null) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.teal.shade700,
          content: Text('PDF guardado en: $ruta'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text('Error al exportar PDF: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _exportando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filas = _filtrados;
    final colorScheme = Theme.of(context).colorScheme;
    final deshabilitarExportar = filas.isEmpty || _exportando;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado + Botones Excel / PDF
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Reportes y Cortes de Caja',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Consulta ingresos por rango de fechas y exporta a Excel o PDF.',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ],
              ),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: deshabilitarExportar ? null : _exportarExcel,
                    icon: const Icon(Icons.table_chart_outlined),
                    label: const Text('Exportar Excel'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: deshabilitarExportar ? null : _exportarPdf,
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('Exportar PDF'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Barra de filtros
          Card(
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 16,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _seleccionarFecha(esInicio: true),
                    icon: const Icon(Icons.date_range, size: 18),
                    label: Text('Desde: ${_fmtFecha(_fechaInicio)}'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _seleccionarFecha(esInicio: false),
                    icon: const Icon(Icons.event_available, size: 18),
                    label: Text('Hasta: ${_fmtFecha(_fechaFin)}'),
                  ),
                  SizedBox(
                    width: 210,
                    child: DropdownButtonFormField<String>(
                      value: _tipoFiltro,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de movimiento',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Todos', child: Text('Todos')),
                        DropdownMenuItem(
                          value: 'Pago Membresía',
                          child: Text('Pago Membresía'),
                        ),
                        DropdownMenuItem(
                          value: 'Venta Tienda',
                          child: Text('Venta Tienda'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _tipoFiltro = val);
                      },
                    ),
                  ),
                  SizedBox(
                    width: 190,
                    child: DropdownButtonFormField<String>(
                      value: _metodoFiltro,
                      decoration: const InputDecoration(
                        labelText: 'Método de pago',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Todos', child: Text('Todos')),
                        DropdownMenuItem(
                          value: 'Efectivo',
                          child: Text('Efectivo'),
                        ),
                        DropdownMenuItem(
                          value: 'Transferencia',
                          child: Text('Transferencia'),
                        ),
                        DropdownMenuItem(
                          value: 'Tarjeta',
                          child: Text('Tarjeta'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _metodoFiltro = val);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Resumen del corte
          Row(
            children: [
              Expanded(
                child: _ResumenCorteCard(
                  titulo: 'Membresías (Pagos)',
                  monto: _totalPagos,
                  color: Colors.teal,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _ResumenCorteCard(
                  titulo: 'Tienda (Ventas)',
                  monto: _totalVentas,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _ResumenCorteCard(
                  titulo: 'Total del Corte',
                  monto: _totalGeneral,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Tabla de movimientos
          Expanded(
            child: Card(
              elevation: 1,
              child: filas.isEmpty
                  ? Center(
                      child: Text(
                        'No hay movimientos con los filtros seleccionados.',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    )
                  : SizedBox(
                      width: double.infinity,
                      child: SingleChildScrollView(
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('Fecha')),
                            DataColumn(label: Text('Tipo')),
                            DataColumn(label: Text('Referencia')),
                            DataColumn(label: Text('Método de pago')),
                            DataColumn(label: Text('Monto'), numeric: true),
                          ],
                          rows: filas.map((m) {
                            return DataRow(
                              cells: [
                                DataCell(
                                  Text(_fmtFecha(m['fecha'] as DateTime)),
                                ),
                                DataCell(Text(m['tipo'] as String)),
                                DataCell(Text(m['referencia'] as String)),
                                DataCell(Text(m['metodo'] as String)),
                                DataCell(
                                  Text(
                                    '\$${(m['monto'] as double).toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResumenCorteCard extends StatelessWidget {
  final String titulo;
  final double monto;
  final Color color;

  const _ResumenCorteCard({
    required this.titulo,
    required this.monto,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '\$${monto.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}