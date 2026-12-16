import 'package:flutter/material.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _periodoSeleccionado = 'Hoy';

  // Métricas de ejemplo alineadas a Miembros, Asistencias, Pagos, Ventas y Productos
  final Map<String, Map<String, dynamic>> _datosPorPeriodo = {
    'Hoy': {
      'sociosActivos': 142,
      'asistencias': 48,
      'ingresosPagos': 3150.00,
      'ingresosVentas': 890.00,
      'efectivo': 2140.00,
      'transferencia': 1100.00,
      'tarjeta': 800.00,
    },
    'Esta Semana': {
      'sociosActivos': 142,
      'asistencias': 286,
      'ingresosPagos': 14800.00,
      'ingresosVentas': 4320.00,
      'efectivo': 9420.00,
      'transferencia': 5600.00,
      'tarjeta': 4100.00,
    },
    'Este Mes': {
      'sociosActivos': 142,
      'asistencias': 1120,
      'ingresosPagos': 56400.00,
      'ingresosVentas': 16750.00,
      'efectivo': 35200.00,
      'transferencia': 21850.00,
      'tarjeta': 16100.00,
    },
  };

  // Productos con Cantidad_Stock <= Stock_Minimo
  final List<Map<String, dynamic>> _stockBajo = [
    {
      'nombre': 'Bebida Isotónica 600ml',
      'categoria': 'Hidratacion',
      'stock': 4,
      'stockMinimo': 6,
    },
    {
      'nombre': 'Pre-Entreno (Porción)',
      'categoria': 'Suplementos',
      'stock': 0,
      'stockMinimo': 5,
    },
  ];

  // Socios con membresía por vencer (<= 3 días) o vencida
  final List<Map<String, dynamic>> _seguimientoSocios = [
    {
      'codigo': 'GYM-002',
      'nombre': 'Andrea López Hernández',
      'detalle': 'Vence en 2 días (2026-12-17)',
      'estado': 'Por Vencer',
    },
    {
      'codigo': 'GYM-003',
      'nombre': 'Jorge Ramírez Soto',
      'detalle': 'Venció el 2026-12-10',
      'estado': 'Vencido',
    },
  ];

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'Por Vencer':
        return Colors.orange;
      case 'Vencido':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final datos = _datosPorPeriodo[_periodoSeleccionado]!;
    final ingresosPagos = datos['ingresosPagos'] as double;
    final ingresosVentas = datos['ingresosVentas'] as double;
    final ingresosTotales = ingresosPagos + ingresosVentas;
    final efectivo = datos['efectivo'] as double;
    final transferencia = datos['transferencia'] as double;
    final tarjeta = datos['tarjeta'] as double;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado + Selector de periodo
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dashboard General',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Resumen operativo de membresías, asistencias, ventas e inventario.',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ],
              ),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'Hoy', label: Text('Hoy')),
                  ButtonSegment(
                    value: 'Esta Semana',
                    label: Text('Esta Semana'),
                  ),
                  ButtonSegment(value: 'Este Mes', label: Text('Este Mes')),
                ],
                selected: {_periodoSeleccionado},
                onSelectionChanged: (valores) {
                  setState(() => _periodoSeleccionado = valores.first);
                },
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 4 Tarjetas KPI principales
          Row(
            children: [
              Expanded(
                child: _KpiCard(
                  titulo: 'Socios Activos',
                  valor: '${datos['sociosActivos']}',
                  subtitulo: 'Estado = Activo',
                  icono: Icons.people,
                  color: Colors.teal,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _KpiCard(
                  titulo: 'Asistencias ($_periodoSeleccionado)',
                  valor: '${datos['asistencias']}',
                  subtitulo: 'Entradas registradas',
                  icono: Icons.how_to_reg,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _KpiCard(
                  titulo: 'Ingresos Totales',
                  valor: '\$${ingresosTotales.toStringAsFixed(2)}',
                  subtitulo:
                      'Pagos: \$${ingresosPagos.toStringAsFixed(0)} • Tienda: \$${ingresosVentas.toStringAsFixed(0)}',
                  icono: Icons.attach_money,
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _KpiCard(
                  titulo: 'Stock Bajo / Agotado',
                  valor: '${_stockBajo.length}',
                  subtitulo: 'Cantidad_Stock <= Stock_Minimo',
                  icono: Icons.warning_amber_rounded,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Sección inferior: Métodos de pago + Alertas de inventario y vencimientos
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Desglose por Metodo_Pago
                Expanded(
                  flex: 4,
                  child: Card(
                    elevation: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ingresos por Método de Pago',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Consolidado de Pagos y Ventas ($_periodoSeleccionado)',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const Divider(height: 24),
                          _MetodoPagoFila(
                            metodo: 'Efectivo',
                            monto: efectivo,
                            total: ingresosTotales,
                            icono: Icons.payments,
                            color: Colors.green,
                          ),
                          const SizedBox(height: 16),
                          _MetodoPagoFila(
                            metodo: 'Transferencia',
                            monto: transferencia,
                            total: ingresosTotales,
                            icono: Icons.account_balance,
                            color: Colors.blue,
                          ),
                          const SizedBox(height: 16),
                          _MetodoPagoFila(
                            metodo: 'Tarjeta',
                            monto: tarjeta,
                            total: ingresosTotales,
                            icono: Icons.credit_card,
                            color: Colors.deepPurple,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),

                // Alertas de Stock Bajo y Seguimiento de Membresías
                Expanded(
                  flex: 6,
                  child: Column(
                    children: [
                      Expanded(
                        child: Card(
                          elevation: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Alertas de Inventario (Stock Bajo)',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Expanded(
                                  child: _stockBajo.isEmpty
                                      ? const Center(
                                          child: Text(
                                            'Todos los productos están por encima de su stock mínimo.',
                                          ),
                                        )
                                      : ListView.separated(
                                          itemCount: _stockBajo.length,
                                          separatorBuilder: (_, __) =>
                                              const Divider(height: 1),
                                          itemBuilder: (context, index) {
                                            final prod = _stockBajo[index];
                                            return ListTile(
                                              dense: true,
                                              leading: Icon(
                                                Icons.inventory_2,
                                                color: Colors.orange.shade800,
                                              ),
                                              title: Text(prod['nombre']),
                                              subtitle: Text(
                                                'Categoría: ${prod['categoria']} • Mínimo: ${prod['stockMinimo']}',
                                              ),
                                              trailing: Chip(
                                                label: Text(
                                                  'Stock: ${prod['stock']}',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.red.shade800,
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: Card(
                          elevation: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Seguimiento de Membresías (Por Vencer / Vencidas)',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Expanded(
                                  child: ListView.separated(
                                    itemCount: _seguimientoSocios.length,
                                    separatorBuilder: (_, __) =>
                                        const Divider(height: 1),
                                    itemBuilder: (context, index) {
                                      final s = _seguimientoSocios[index];
                                      final estado = s['estado']!;
                                      return ListTile(
                                        dense: true,
                                        leading: Icon(
                                          Icons.card_membership,
                                          color: _colorEstado(estado),
                                        ),
                                        title: Text(
                                          '${s['nombre']} (${s['codigo']})',
                                        ),
                                        subtitle: Text(s['detalle']!),
                                        trailing: Chip(
                                          label: Text(
                                            estado,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: _colorEstado(estado),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final String subtitulo;
  final IconData icono;
  final Color color;

  const _KpiCard({
    required this.titulo,
    required this.valor,
    required this.subtitulo,
    required this.icono,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    titulo,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                CircleAvatar(
                  radius: 18,
                  backgroundColor: color.withValues(alpha: 0.14),
                  child: Icon(icono, size: 18, color: color),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              valor,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetodoPagoFila extends StatelessWidget {
  final String metodo;
  final double monto;
  final double total;
  final IconData icono;
  final Color color;

  const _MetodoPagoFila({
    required this.metodo,
    required this.monto,
    required this.total,
    required this.icono,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final proporcion = total > 0 ? (monto / total).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icono, size: 18, color: color),
                const SizedBox(width: 8),
                Text(
                  metodo,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            Text(
              '\$${monto.toStringAsFixed(2)} (${(proporcion * 100).toStringAsFixed(0)}%)',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: proporcion,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
          color: color,
          backgroundColor: color.withValues(alpha: 0.14),
        ),
      ],
    );
  }
}