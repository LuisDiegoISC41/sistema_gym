import 'package:flutter/material.dart';
import '../widgets/qr_asistencia.dart';

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  final TextEditingController _busquedaController = TextEditingController();
  String _origenSeleccionado = 'Recepcion';

  String _qrPayload = 'GYM|2026-12-21|INICIAL-DEMO';
  String _qrFecha = '2026-12-21';
  bool _cargandoQr = false;

  // Datos de ejemplo alineados a las tablas Miembros, Planes y Pagos
  final List<Map<String,dynamic>> _sociosDemo = [
    {
      'idMiembro': '11111111-1111-1111-1111-111111111111',
      'pagoId': 'aaaa1111-1111-1111-1111-111111111111',
      'codigo': 'GYM-001',
      'nombre': 'Carlos Mendoza Ruiz',
      'plan': 'Mensualidad General',
      'fechaFin': '2027-01-10',
      'estado': 'Activo',
      'diasRestantes': 26,
    },
    {
      'idMiembro': '22222222-2222-2222-2222-222222222222',
      'pagoId': 'bbbb2222-2222-2222-2222-222222222222',
      'codigo': 'GYM-002',
      'nombre': 'Andrea López Hernández',
      'plan': 'Trimestral VIP',
      'fechaFin': '2026-12-17',
      'estado': 'Por Vencer',
      'diasRestantes': 2,
    },
    {
      'idMiembro': '33333333-3333-3333-3333-333333333333',
      'pagoId': 'cccc3333-3333-3333-3333-333333333333',
      'codigo': 'GYM-003',
      'nombre': 'Jorge Ramírez Soto',
      'plan': 'Mensualidad Estudiante',
      'fechaFin': '2026-12-10',
      'estado': 'Vencido',
      'diasRestantes': -5,
    },
    {
      'idMiembro': '44444444-4444-4444-4444-444444444444',
      'pagoId': 'dddd4444-4444-4444-4444-444444444444',
      'codigo': 'GYM-004',
      'nombre': 'Juan Soto Lopez',
      'plan': 'Mensualidad Estudiante',
      'fechaFin': '2026-12-10',
      'estado': 'Por Vencer',
      'diasRestantes': 1,
    },
  ];

  // Historial reciente de la tabla Asistencias
  final List<Map<String, dynamic>> _asistenciasHoy = [
    {
      'hora': '19:15',
      'codigo': 'GYM-001',
      'nombre': 'Carlos Mendoza Ruiz',
      'origen': 'Escaneo QR',
      'estado': 'Activo',
    },
    {
      'hora': '18:40',
      'codigo': 'GYM-002',
      'nombre': 'Andrea López Hernández',
      'origen': 'Recepcion',
      'estado': 'Por Vencer',
    },
  ];

  Map<String, dynamic>? _socioEncontrado;

  @override
  void initState() {
    super.initState();
    _socioEncontrado = _sociosDemo.first;
    _rotarQrDia();
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  Future<void> _rotarQrDia() async {
    setState(() => _cargandoQr = true);

    // Sustituye este bloque por POST /api/asistencias/qr-dia en tu repositorio
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final ahora = DateTime.now();
    final fecha =
        '${ahora.year.toString().padLeft(4, '0')}-${ahora.month.toString().padLeft(2, '0')}-${ahora.day.toString().padLeft(2, '0')}';
    final nonce = ahora.millisecondsSinceEpoch.toRadixString(36).toUpperCase();

    if (!mounted) return;
    setState(() {
      _qrFecha = fecha;
      _qrPayload = 'GYM|$fecha|$nonce';
      _cargandoQr = false;
    });
  }

  void _buscarSocio(String query) {
    final texto = query.trim().toLowerCase();
    if (texto.isEmpty) return;

    final encontrado = _sociosDemo.where((s) {
      return s['codigo'].toString().toLowerCase().contains(texto) ||
          s['nombre'].toString().toLowerCase().contains(texto);
    }).firstOrNull;

    setState(() {
      _socioEncontrado = encontrado;
    });

    if (encontrado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se encontró ningún socio con ese código o nombre.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _registrarAsistencia() {
    if (_socioEncontrado == null) return;

    final estado = _socioEncontrado!['estado'] as String;
    if (estado == 'Vencido' || estado == 'Inactivo') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(
            'Acceso denegado: la membresía de ${_socioEncontrado!['nombre']} está $estado.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final ahora = TimeOfDay.now();
    final horaTexto =
        '${ahora.hour.toString().padLeft(2, '0')}:${ahora.minute.toString().padLeft(2, '0')}';

    setState(() {
      _asistenciasHoy.insert(0, {
        'hora': horaTexto,
        'codigo': _socioEncontrado!['codigo'],
        'nombre': _socioEncontrado!['nombre'],
        'origen': _origenSeleccionado,
        'estado': estado,
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.teal.shade700,
        content: Text(
          'Entrada registrada (${_origenSeleccionado}) para ${_socioEncontrado!['nombre']}.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'Activo':
        return Colors.green;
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
    final colorScheme = Theme.of(context).colorScheme;
    final porVencer =
        _sociosDemo.where((s) => s['estado'] == 'Por Vencer').toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado superior
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recepción y Control de Acceso',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Muestra el QR del día, busca socios y registra asistencias.',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ],
              ),
              Chip(
                avatar: const Icon(Icons.people, size: 18),
                label: Text('Asistencias hoy: ${_asistenciasHoy.length}'),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Contenido principal en 2 columnas
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // COLUMNA IZQUIERDA: Buscador + Ficha del Socio
                Expanded(
                  flex: 5,
                  child: Column(
                    children: [
                      Card(
                        elevation: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Verificar Socio',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _busquedaController,
                                      autofocus: true,
                                      onSubmitted: _buscarSocio,
                                      decoration: InputDecoration(
                                        hintText:
                                            'Código (ej. GYM-001) o nombre...',
                                        prefixIcon:
                                            const Icon(Icons.qr_code_scanner),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        suffixIcon: IconButton(
                                          icon: const Icon(Icons.clear),
                                          onPressed: () {
                                            _busquedaController.clear();
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  FilledButton.icon(
                                    onPressed: () =>
                                        _buscarSocio(_busquedaController.text),
                                    icon: const Icon(Icons.search),
                                    label: const Text('Buscar'),
                                    style: FilledButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 18,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  const Text('Origen de entrada: '),
                                  const SizedBox(width: 8),
                                  SegmentedButton<String>(
                                    segments: const [
                                      ButtonSegment(
                                        value: 'Recepcion',
                                        label: Text('Recepción'),
                                        icon: Icon(Icons.desk, size: 16),
                                      ),
                                      ButtonSegment(
                                        value: 'Escaneo QR',
                                        label: Text('QR'),
                                        icon: Icon(Icons.qr_code, size: 16),
                                      ),
                                      ButtonSegment(
                                        value: 'Manual',
                                        label: Text('Manual'),
                                        icon: Icon(Icons.edit, size: 16),
                                      ),
                                    ],
                                    selected: {_origenSeleccionado},
                                    onSelectionChanged: (valores) {
                                      setState(() {
                                        _origenSeleccionado = valores.first;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Tarjeta de resultado del socio
                      if (_socioEncontrado != null)
                        Expanded(
                          child: Card(
                            elevation: 1,
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 28,
                                        backgroundColor:
                                            colorScheme.primaryContainer,
                                        child: Text(
                                          _socioEncontrado!['nombre']
                                              .toString()
                                              .substring(0, 1),
                                          style: TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                            color: colorScheme.primary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _socioEncontrado!['nombre'],
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              'Código: ${_socioEncontrado!['codigo']}',
                                              style: TextStyle(
                                                color: Colors.grey.shade700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _colorEstado(
                                            _socioEncontrado!['estado'],
                                          ).withValues(alpha: 0.15),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          _socioEncontrado!['estado'],
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: _colorEstado(
                                              _socioEncontrado!['estado'],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Divider(height: 28),
                                  _InfoFila(
                                    icono: Icons.card_membership,
                                    titulo: 'Plan actual',
                                    valor: _socioEncontrado!['plan'],
                                  ),
                                  const SizedBox(height: 10),
                                  _InfoFila(
                                    icono: Icons.event,
                                    titulo: 'Vencimiento (Fecha_Fin)',
                                    valor:
                                        '${_socioEncontrado!['fechaFin']} (${_socioEncontrado!['diasRestantes']} días)',
                                  ),
                                  const Spacer(),
                                  SizedBox(
                                    width: double.infinity,
                                    child: FilledButton.icon(
                                      onPressed: _registrarAsistencia,
                                      icon: const Icon(Icons.check_circle),
                                      label: const Text(
                                        'Registrar Asistencia',
                                        style: TextStyle(fontSize: 16),
                                      ),
                                      style: FilledButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                      ),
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
                const SizedBox(width: 20),

                // COLUMNA DERECHA: Alertas + QR del Día + Últimas asistencias
                Expanded(
                  flex: 6,
                  child: Column(
                    children: [
                      // Alerta rápida de vencimientos próximos
                      Card(
                        color: Colors.orange.shade50,
                        elevation: 0,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Icon(
                                Icons.notifications_active,
                                color: Colors.orange.shade800,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  porVencer.isEmpty
                                      ? 'Sin membresías por vencer en los próximos 3 días.'
                                      : 'Aviso: ${porVencer.length} socio(s) con plan por vencer en <= 3 días (${porVencer.map((e) => e['nombre']).join(', ')}).',
                                  style: TextStyle(
                                    color: Colors.orange.shade900,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // QR dinámico del día para que escaneen los socios
                      QrAsistencia(
                        payloadQr: _qrPayload,
                        fechaEtiqueta: _qrFecha,
                        cargando: _cargandoQr,
                        onRotarQr: _rotarQrDia,
                      ),
                      const SizedBox(height: 12),

                      // Tabla de entradas recientes
                      Expanded(
                        child: Card(
                          elevation: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Últimas Asistencias Registradas Hoy',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Expanded(
                                  child: ListView.separated(
                                    itemCount: _asistenciasHoy.length,
                                    separatorBuilder: (_, __) =>
                                        const Divider(height: 1),
                                    itemBuilder: (context, index) {
                                      final item = _asistenciasHoy[index];
                                      return ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor:
                                              colorScheme.secondaryContainer,
                                          child: Text(
                                            item['hora']!,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        title: Text(item['nombre']!),
                                        subtitle: Text(
                                          '${item['codigo']} • Origen: ${item['origen']}',
                                        ),
                                        trailing: Chip(
                                          label: Text(
                                            item['estado']!,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: _colorEstado(
                                                item['estado']!,
                                              ),
                                              fontWeight: FontWeight.bold,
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

class _InfoFila extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String valor;

  const _InfoFila({
    required this.icono,
    required this.titulo,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icono, size: 20, color: Colors.grey.shade700),
        const SizedBox(width: 10),
        Text(
          '$titulo: ',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        Expanded(child: Text(valor)),
      ],
    );
  }
}