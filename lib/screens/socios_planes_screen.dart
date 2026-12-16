import 'package:flutter/material.dart';

class SociosPlanesScreen extends StatefulWidget {
  const SociosPlanesScreen({super.key});

  @override
  State<SociosPlanesScreen> createState() => _SociosPlanesScreenState();
}

class _SociosPlanesScreenState extends State<SociosPlanesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _filtroController = TextEditingController();

  String _estadoFiltro = 'Todos';
  String _textoFiltro = '';

  final List<Map<String, dynamic>> _planes = [
    {
      'id': 'plan-1',
      'nombre': 'Mensualidad General',
      'duracion': 30,
      'precio': 450.00,
      'descripcion': 'Acceso completo al área de pesas y cardio.',
      'activo': true,
    },
    {
      'id': 'plan-2',
      'nombre': 'Trimestral VIP',
      'duracion': 90,
      'precio': 1200.00,
      'descripcion': '3 meses con seguimiento de rutina y acceso total.',
      'activo': true,
    },
    {
      'id': 'plan-3',
      'nombre': 'Visita / Día',
      'duracion': 1,
      'precio': 50.00,
      'descripcion': 'Pase diario sin compromiso.',
      'activo': true,
    },
  ];

  final List <Map<String, dynamic>> _miembros = [
    {
      'id': 'miembro-1',
      'codigo': 'GYM-001',
      'nombre': 'Carlos',
      'apellidoPaterno': 'Mendoza',
      'apellidoMaterno': 'Ruiz',
      'telefono': '7751234567',
      'estado': 'Activo',
      'planActual': 'Mensualidad General',
      'fechaFin': '2027-01-10',
    },
    {
      'id': 'miembro-2',
      'codigo': 'GYM-002',
      'nombre': 'Andrea',
      'apellidoPaterno': 'López',
      'apellidoMaterno': 'Hernández',
      'telefono': '7759876543',
      'estado': 'Por Vencer',
      'planActual': 'Trimestral VIP',
      'fechaFin': '2026-12-18',
    },
    {
      'id': 'miembro-3',
      'codigo': 'GYM-003',
      'nombre': 'Jorge',
      'apellidoPaterno': 'Ramírez',
      'apellidoMaterno': 'Soto',
      'telefono': '7755551122',
      'estado': 'Vencido',
      'planActual': 'Mensualidad General',
      'fechaFin': '2026-12-10',
    },
    {
      'id': 'miembro-4',
      'codigo': 'GYM-004',
      'nombre': 'Valeria',
      'apellidoPaterno': 'Castillo',
      'apellidoMaterno': 'Paz',
      'telefono': '7754443322',
      'estado': 'Inactivo',
      'planActual': 'Sin plan',
      'fechaFin': '-',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _filtroController.dispose();
    super.dispose();
  }

  List <Map<String, dynamic>> get _miembrosFiltrados {
    return _miembros.where((m) {
      final cumpleEstado =
          _estadoFiltro == 'Todos' || m['estado'] == _estadoFiltro;
      final nombreCompleto =
          '${m['codigo']} ${m['nombre']} ${m['apellidoPaterno']} ${m['apellidoMaterno']}'
              .toLowerCase();
      final cumpleTexto =
          _textoFiltro.trim().isEmpty || nombreCompleto.contains(_textoFiltro);
      return cumpleEstado && cumpleTexto;
    }).toList();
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

  String _formatearFecha(DateTime fecha) {
    final y = fecha.year.toString().padLeft(4, '0');
    final m = fecha.month.toString().padLeft(2, '0');
    final d = fecha.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  void _abrirDialogoNuevoSocio() {
    final codigoCtrl = TextEditingController(
      text: 'GYM-${(_miembros.length + 1).toString().padLeft(3, '0')}',
    );
    final nombreCtrl = TextEditingController();
    final apPaternoCtrl = TextEditingController();
    final apMaternoCtrl = TextEditingController();
    final telefonoCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Registrar Nuevo Socio'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: codigoCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Código de socio (Codigo_miembro)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nombreCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre(s) *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: apPaternoCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Apellido paterno',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: apMaternoCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Apellido materno',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: telefonoCtrl,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono (10 dígitos)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (nombreCtrl.text.trim().isEmpty ||
                    codigoCtrl.text.trim().isEmpty) {
                  return;
                }
                setState(() {
                  _miembros.add({
                    'id': 'miembro-${DateTime.now().millisecondsSinceEpoch}',
                    'codigo': codigoCtrl.text.trim(),
                    'nombre': nombreCtrl.text.trim(),
                    'apellidoPaterno': apPaternoCtrl.text.trim(),
                    'apellidoMaterno': apMaternoCtrl.text.trim(),
                    'telefono': telefonoCtrl.text.trim(),
                    'estado': 'Inactivo',
                    'planActual': 'Sin plan',
                    'fechaFin': '-',
                  });
                });
                Navigator.pop(context);
              },
              child: const Text('Guardar Socio'),
            ),
          ],
        );
      },
    );
  }

  void _abrirDialogoRegistrarPago(Map<String, dynamic> miembro) {
    final planesActivos = _planes.where((p) => p['activo'] == true).toList();
    if (planesActivos.isEmpty) return;

    Map<String, dynamic> planSeleccionado = planesActivos.first;
    String metodoPago = 'Efectivo';
    DateTime fechaInicio = DateTime.now();
    final montoCtrl = TextEditingController(
      text: (planSeleccionado['precio'] as double).toStringAsFixed(2),
    );

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final duracion = planSeleccionado['duracion'] as int;
            final fechaFin = fechaInicio.add(Duration(days: duracion));

            return AlertDialog(
              title: Text(
                'Registrar Pago — ${miembro['nombre']} ${miembro['apellidoPaterno']}',
              ),
              content: SizedBox(
                width: 440,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<Map<String, dynamic>>(
                      value: planSeleccionado,
                      decoration: const InputDecoration(
                        labelText: 'Plan (Planes)',
                        border: OutlineInputBorder(),
                      ),
                      items: planesActivos.map((plan) {
                        return DropdownMenuItem(
                          value: plan,
                          child: Text(
                            '${plan['nombre']} (${plan['duracion']} días — \$${(plan['precio'] as double).toStringAsFixed(2)})',
                          ),
                        );
                      }).toList(),
                      onChanged: (nuevoPlan) {
                        if (nuevoPlan == null) return;
                        setDialogState(() {
                          planSeleccionado = nuevoPlan;
                          montoCtrl.text = (nuevoPlan['precio'] as double)
                              .toStringAsFixed(2);
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final elegida = await showDatePicker(
                                context: context,
                                initialDate: fechaInicio,
                                firstDate: DateTime(2024),
                                lastDate: DateTime(2030),
                              );
                              if (elegida != null) {
                                setDialogState(() => fechaInicio = elegida);
                              }
                            },
                            icon: const Icon(Icons.calendar_today, size: 16),
                            label: Text('Inicio: ${_formatearFecha(fechaInicio)}'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Fecha_Fin calculada',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                            child: Text(_formatearFecha(fechaFin)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: montoCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Monto_Pagado',
                              prefixText: '\$ ',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: metodoPago,
                            decoration: const InputDecoration(
                              labelText: 'Metodo_Pago',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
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
                              if (val != null) {
                                setDialogState(() => metodoPago = val);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      miembro['planActual'] = planSeleccionado['nombre'];
                      miembro['fechaFin'] = _formatearFecha(fechaFin);
                      miembro['estado'] = 'Activo';
                    });
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Pago registrado en $metodoPago para ${miembro['nombre']}.',
                        ),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: const Text('Confirmar Pago'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _abrirDialogoNuevoPlan() {
    final nombreCtrl = TextEditingController();
    final duracionCtrl = TextEditingController(text: '30');
    final precioCtrl = TextEditingController(text: '450.00');
    final descCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Nuevo Plan de Membresía'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del plan *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: duracionCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Duración (días) *',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: precioCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Precio *',
                          prefixText: '\$ ',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Descripción (opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                final duracion = int.tryParse(duracionCtrl.text.trim()) ?? 0;
                final precio = double.tryParse(precioCtrl.text.trim()) ?? -1;
                if (nombreCtrl.text.trim().isEmpty ||
                    duracion <= 0 ||
                    precio < 0) {
                  return;
                }
                setState(() {
                  _planes.add({
                    'id': 'plan-${DateTime.now().millisecondsSinceEpoch}',
                    'nombre': nombreCtrl.text.trim(),
                    'duracion': duracion,
                    'precio': precio,
                    'descripcion': descCtrl.text.trim().isEmpty
                        ? null
                        : descCtrl.text.trim(),
                    'activo': true,
                  });
                });
                Navigator.pop(context);
              },
              child: const Text('Guardar Plan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Socios, Planes y Pagos',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _abrirDialogoNuevoPlan,
                    icon: const Icon(Icons.add_card),
                    label: const Text('Nuevo Plan'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: _abrirDialogoNuevoSocio,
                    icon: const Icon(Icons.person_add),
                    label: const Text('Nuevo Socio'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(icon: Icon(Icons.people), text: 'Padrón de Socios'),
              Tab(icon: Icon(Icons.card_membership), text: 'Catálogo de Planes'),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTabSocios(),
                _buildTabPlanes(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabSocios() {
    const estados = ['Todos', 'Activo', 'Por Vencer', 'Vencido', 'Inactivo'];
    final lista = _miembrosFiltrados;

    return Column(
      children: [
        Row(
          children: [
            SizedBox(
              width: 320,
              child: TextField(
                controller: _filtroController,
                onChanged: (val) {
                  setState(() => _textoFiltro = val.toLowerCase());
                },
                decoration: InputDecoration(
                  hintText: 'Buscar por código o nombre...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Wrap(
                spacing: 8,
                children: estados.map((estado) {
                  final seleccionado = _estadoFiltro == estado;
                  return ChoiceChip(
                    label: Text(estado),
                    selected: seleccionado,
                    onSelected: (_) {
                      setState(() => _estadoFiltro = estado);
                    },
                  );
                }).toList(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Card(
            elevation: 1,
            child: SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Código')),
                    DataColumn(label: Text('Nombre completo')),
                    DataColumn(label: Text('Teléfono')),
                    DataColumn(label: Text('Plan actual')),
                    DataColumn(label: Text('Vence')),
                    DataColumn(label: Text('Estado')),
                    DataColumn(label: Text('Acción')),
                  ],
                  rows: lista.map((m) {
                    final nombreCompleto =
                        '${m['nombre']} ${m['apellidoPaterno'] ?? ''} ${m['apellidoMaterno'] ?? ''}'
                            .trim();
                    final estado = m['estado'] as String;
                    return DataRow(
                      cells: [
                        DataCell(Text(m['codigo'])),
                        DataCell(Text(nombreCompleto)),
                        DataCell(Text(m['telefono'] ?? '-')),
                        DataCell(Text(m['planActual'])),
                        DataCell(Text(m['fechaFin'])),
                        DataCell(
                          Chip(
                            label: Text(
                              estado,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: _colorEstado(estado),
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          FilledButton.tonalIcon(
                            onPressed: () => _abrirDialogoRegistrarPago(m),
                            icon: const Icon(Icons.payments, size: 16),
                            label: const Text('Cobrar / Renovar'),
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
    );
  }

  Widget _buildTabPlanes() {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.5,
      ),
      itemCount: _planes.length,
      itemBuilder: (context, index) {
        final plan = _planes[index];
        final activo = plan['activo'] as bool;

        return Card(
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        plan['nombre'],
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Switch(
                      value: activo,
                      onChanged: (val) {
                        setState(() => plan['activo'] = val);
                      },
                    ),
                  ],
                ),
                Text(
                  '\$${(plan['precio'] as double).toStringAsFixed(2)} • ${plan['duracion']} días',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Text(
                    plan['descripcion'] ?? 'Sin descripción',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}