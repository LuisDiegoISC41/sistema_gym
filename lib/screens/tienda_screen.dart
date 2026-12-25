import 'package:flutter/material.dart';
import '../models/producto_model.dart';
import '../services/gimnasio_repository.dart';

class TiendaScreen extends StatefulWidget {
  const TiendaScreen({super.key});

  @override
  State<TiendaScreen> createState() => _TiendaScreenState();
}

class _TiendaScreenState extends State<TiendaScreen> {
  final TextEditingController _busquedaController = TextEditingController();
  final GymRepository _repo = GymRepository();

  String _categoriaSeleccionada = 'Todas';
  String _textoBusqueda = '';
  String _metodoPago = 'Efectivo';
  int _contadorFolio = 1001;
  bool _cargando = false;
  bool _cobrando = false;
  String? _avisoApi;

  // ID de usuario de sesión (reemplázalo por el usuario autenticado en SQL Server)
  static const String _usuarioIdSesion = '00000000-0000-0000-0000-000000000001';

  static const List<String> _categorias = [
    'Todas',
    'Hidratacion',
    'Suplementos',
    'Dulces',
    'Accesorios',
    'Otros',
  ];

  // Datos de respaldo alineados a la tabla Productos
  final List<Map<String, dynamic>> _productos = [
    {
      'id': 'prod-1',
      'codigoBarra': '7501001',
      'nombre': 'Agua Natural 1L',
      'categoria': 'Hidratacion',
      'precioCosto': 8.00,
      'precioVenta': 15.00,
      'stock': 24,
      'stockMinimo': 10,
      'activo': true,
    },
    {
      'id': 'prod-2',
      'codigoBarra': '7501002',
      'nombre': 'Bebida Isotónica 600ml',
      'categoria': 'Hidratacion',
      'precioCosto': 16.00,
      'precioVenta': 28.00,
      'stock': 4,
      'stockMinimo': 6,
      'activo': true,
    },
    {
      'id': 'prod-3',
      'codigoBarra': '7502001',
      'nombre': 'Proteína Whey (Scoop)',
      'categoria': 'Suplementos',
      'precioCosto': 20.00,
      'precioVenta': 38.00,
      'stock': 30,
      'stockMinimo': 8,
      'activo': true,
    },
    {
      'id': 'prod-4',
      'codigoBarra': '7502002',
      'nombre': 'Pre-Entreno (Porción)',
      'categoria': 'Suplementos',
      'precioCosto': 18.00,
      'precioVenta': 35.00,
      'stock': 0,
      'stockMinimo': 5,
      'activo': true,
    },
    {
      'id': 'prod-5',
      'codigoBarra': '7503001',
      'nombre': 'Barra Energética Proteica',
      'categoria': 'Dulces',
      'precioCosto': 19.00,
      'precioVenta': 32.00,
      'stock': 14,
      'stockMinimo': 5,
      'activo': true,
    },
    {
      'id': 'prod-6',
      'codigoBarra': '7504001',
      'nombre': 'Straps de Levantamiento',
      'categoria': 'Accesorios',
      'precioCosto': 110.00,
      'precioVenta': 220.00,
      'stock': 5,
      'stockMinimo': 3,
      'activo': true,
    },
  ];

  // Renglones del carrito (Detalle_Ventas)
  final List<Map<String, Object>> _carrito = [];

  @override
  void initState() {
    super.initState();
    _sincronizarProductosApi();
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  Future<void> _sincronizarProductosApi() async {
    setState(() {
      _cargando = true;
      _avisoApi = null;
    });

    try {
      final List<ProductoModel> remotos = await _repo.obtenerProductos(
        categoria: _categoriaSeleccionada,
        busqueda: _textoBusqueda,
      );
      if (!mounted) return;
      setState(() {
        _productos
          ..clear()
          ..addAll(
            remotos.map(
              (p) => <String, dynamic>{
                'id': p.id,
                'codigoBarra': p.codigoBarra,
                'nombre': p.nombre,
                'categoria': p.categoria,
                'precioCosto': 0.0,
                'precioVenta': p.precioVenta,
                'stock': p.cantidadStock,
                'stockMinimo': p.stockMinimo,
                'activo': p.activo,
              },
            ),
          );
        _cargando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _avisoApi = 'Sin conexión a API: usando catálogo local de prueba.';
      });
    }
  }

  List<Map<String, dynamic>> get _productosFiltrados {
    return _productos.where((p) {
      if (p['activo'] != true) return false;
      final cumpleCategoria = _categoriaSeleccionada == 'Todas' ||
          p['categoria'] == _categoriaSeleccionada;
      final texto = '${p['codigoBarra'] ?? ''} ${p['nombre']}'.toLowerCase();
      final cumpleTexto =
          _textoBusqueda.trim().isEmpty || texto.contains(_textoBusqueda);
      return cumpleCategoria && cumpleTexto;
    }).toList();
  }

  double get _subtotal {
    return _carrito.fold(
      0.0,
      (acum, item) =>
          acum + ((item['precio'] as double) * (item['cantidad'] as int)),
    );
  }

  double get _total => _subtotal;

  void _agregarAlCarrito(Map<String, dynamic> producto) {
    final stockDisponible = producto['stock'] as int;
    if (stockDisponible <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text('Sin stock disponible para "${producto['nombre']}".'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final idx =
        _carrito.indexWhere((item) => item['productoId'] == producto['id']);
    setState(() {
      if (idx >= 0) {
        final cantidadActual = _carrito[idx]['cantidad'] as int;
        if (cantidadActual < stockDisponible) {
          _carrito[idx]['cantidad'] = cantidadActual + 1;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Stock máximo alcanzado ($stockDisponible unidades) para "${producto['nombre']}".',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        _carrito.add({
          'productoId': producto['id'],
          'nombre': producto['nombre'],
          'precio': (producto['precioVenta'] as num).toDouble(),
          'cantidad': 1,
          'stockMax': stockDisponible,
        });
      }
    });
  }

  void _cambiarCantidad(int index, int delta) {
    final item = _carrito[index];
    final nuevaCantidad = (item['cantidad'] as int) + delta;
    final stockMax = item['stockMax'] as int;

    setState(() {
      if (nuevaCantidad <= 0) {
        _carrito.removeAt(index);
      } else if (nuevaCantidad <= stockMax) {
        item['cantidad'] = nuevaCantidad;
      }
    });
  }

  Future<void> _finalizarVenta() async {
    if (_carrito.isEmpty || _cobrando) return;

    setState(() => _cobrando = true);
    final folioLocal = 'VTA-$_contadorFolio';
    final totalCobrado = _total;

    try {
      final detalles = _carrito
          .map(
            (item) => <String, Object>{
              'Producto_id': item['productoId'] as Object,
              'Cantidad': item['cantidad'] as Object,
              'Precio_Unitario': item['precio'] as Object,
            },
          )
          .toList();

      final folioApi = await _repo.registrarVenta(
        usuarioId: _usuarioIdSesion,
        metodoPago: _metodoPago,
        detalles: detalles,
      );

      if (!mounted) return;
      setState(() {
        _carrito.clear();
        _contadorFolio++;
        _cobrando = false;
      });
      await _sincronizarProductosApi();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.teal.shade700,
          content: Text(
            'Venta $folioApi registrada ($_metodoPago) por \$${totalCobrado.toStringAsFixed(2)}.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      // Respaldo local si la API aún no está activa
      if (!mounted) return;
      setState(() {
        for (final item in _carrito) {
          final prod =
              _productos.firstWhere((p) => p['id'] == item['productoId']);
          prod['stock'] = (prod['stock'] as int) - (item['cantidad'] as int);
        }
        _carrito.clear();
        _contadorFolio++;
        _cobrando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.orange.shade800,
          content: Text(
            'Venta $folioLocal guardada en modo local (API: $e).',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _abrirDialogoNuevoProducto() {
    final codigoCtrl = TextEditingController();
    final nombreCtrl = TextEditingController();
    final costoCtrl = TextEditingController(text: '0.00');
    final ventaCtrl = TextEditingController();
    final stockCtrl = TextEditingController(text: '10');
    final stockMinCtrl = TextEditingController(text: '5');
    String categoria = 'Hidratacion';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Nuevo Producto'),
              content: SizedBox(
                width: 440,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: codigoCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Código de barras (opcional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: nombreCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del producto *',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: categoria,
                        decoration: const InputDecoration(
                          labelText: 'Categoría',
                          border: OutlineInputBorder(),
                        ),
                        items: _categorias
                            .where((c) => c != 'Todas')
                            .map(
                              (cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(cat),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => categoria = val);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: costoCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Precio_Costo',
                                prefixText: '\$ ',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: ventaCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Precio_Venta *',
                                prefixText: '\$ ',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: stockCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Cantidad_Stock',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: stockMinCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Stock_Minimo',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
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
                    final precioVenta =
                        double.tryParse(ventaCtrl.text.trim()) ?? -1;
                    final precioCosto =
                        double.tryParse(costoCtrl.text.trim()) ?? 0.0;
                    final stock = int.tryParse(stockCtrl.text.trim()) ?? 0;
                    final stockMin =
                        int.tryParse(stockMinCtrl.text.trim()) ?? 5;

                    if (nombreCtrl.text.trim().isEmpty || precioVenta < 0) {
                      return;
                    }

                    setState(() {
                      _productos.add(<String, dynamic>{
                        'id': 'prod-${DateTime.now().millisecondsSinceEpoch}',
                        'codigoBarra': codigoCtrl.text.trim().isEmpty
                            ? null
                            : codigoCtrl.text.trim(),
                        'nombre': nombreCtrl.text.trim(),
                        'categoria': categoria,
                        'precioCosto': precioCosto,
                        'precioVenta': precioVenta,
                        'stock': stock,
                        'stockMinimo': stockMin,
                        'activo': true,
                      });
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('Guardar Producto'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final productos = _productosFiltrados;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tienda y Punto de Venta',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _avisoApi ??
                        'Selecciona productos o escanea código de barras para registrar una venta.',
                    style: TextStyle(
                      color: _avisoApi != null
                          ? Colors.orange.shade800
                          : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    tooltip: 'Actualizar inventario',
                    onPressed: _cargando ? null : _sincronizarProductosApi,
                    icon: const Icon(Icons.refresh),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _abrirDialogoNuevoProducto,
                    icon: const Icon(Icons.add_box),
                    label: const Text('Nuevo Producto'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Contenedor principal dividido en Catálogo + Carrito
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // COLUMNA IZQUIERDA: Filtros + Grid de Productos
                Expanded(
                  flex: 7,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _busquedaController,
                        onChanged: (val) {
                          setState(() => _textoBusqueda = val.toLowerCase());
                        },
                        onSubmitted: (val) {
                          final exacto = _productos.where(
                            (p) =>
                                (p['codigoBarra'] ?? '').toString() ==
                                val.trim(),
                          );
                          if (exacto.length == 1) {
                            _agregarAlCarrito(exacto.first);
                            _busquedaController.clear();
                            setState(() => _textoBusqueda = '');
                          }
                        },
                        decoration: InputDecoration(
                          hintText:
                              'Buscar producto por nombre o código de barras...',
                          prefixIcon: const Icon(Icons.barcode_reader),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _busquedaController.clear();
                              setState(() => _textoBusqueda = '');
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _categorias.map((cat) {
                          return ChoiceChip(
                            label: Text(cat),
                            selected: _categoriaSeleccionada == cat,
                            onSelected: (_) {
                              setState(() => _categoriaSeleccionada = cat);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: _cargando
                            ? const Center(child: CircularProgressIndicator())
                            : GridView.builder(
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 1.35,
                                ),
                                itemCount: productos.length,
                                itemBuilder: (context, index) {
                                  final p = productos[index];
                                  final stock = p['stock'] as int;
                                  final stockMin = p['stockMinimo'] as int;
                                  final agotado = stock <= 0;
                                  final stockBajo = !agotado && stock <= stockMin;

                                  return Card(
                                    elevation: 1,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(12),
                                      onTap: agotado
                                          ? null
                                          : () => _agregarAlCarrito(p),
                                      child: Padding(
                                        padding: const EdgeInsets.all(14),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  p['categoria'],
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: colorScheme.primary,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: agotado
                                                        ? Colors.red.shade100
                                                        : stockBajo
                                                            ? Colors
                                                                .orange.shade100
                                                            : Colors
                                                                .green.shade100,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                  ),
                                                  child: Text(
                                                    agotado
                                                        ? 'Agotado'
                                                        : 'Stock: $stock',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: agotado
                                                          ? Colors.red.shade800
                                                          : stockBajo
                                                              ? Colors
                                                                  .orange.shade900
                                                              : Colors
                                                                  .green.shade800,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              p['nombre'],
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const Spacer(),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  '\$${(p['precioVenta'] as num).toStringAsFixed(2)}',
                                                  style: const TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                Icon(
                                                  Icons.add_shopping_cart,
                                                  color: agotado
                                                      ? Colors.grey
                                                      : colorScheme.primary,
                                                ),
                                              ],
                                            ),
                                          ],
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
                const SizedBox(width: 20),

                // COLUMNA DERECHA: Carrito y Cobro (Ventas + Detalle_Ventas)
                Expanded(
                  flex: 4,
                  child: Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Ticket de Venta',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Chip(label: Text('Folio: VTA-$_contadorFolio')),
                            ],
                          ),
                          const Divider(height: 24),
                          Expanded(
                            child: _carrito.isEmpty
                                ? Center(
                                    child: Text(
                                      'Aún no hay productos en el carrito.',
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    itemCount: _carrito.length,
                                    separatorBuilder: (_, __) =>
                                        const Divider(height: 12),
                                    itemBuilder: (context, index) {
                                      final item = _carrito[index];
                                      final totalLinea =
                                          (item['precio'] as double) *
                                              (item['cantidad'] as int);
                                      return Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item['nombre'] as String,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                Text(
                                                  '\$${(item['precio'] as double).toStringAsFixed(2)} c/u',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey.shade700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.remove_circle_outline,
                                            ),
                                            onPressed: () =>
                                                _cambiarCantidad(index, -1),
                                          ),
                                          Text(
                                            '${item['cantidad']}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.add_circle_outline,
                                            ),
                                            onPressed: () =>
                                                _cambiarCantidad(index, 1),
                                          ),
                                          SizedBox(
                                            width: 68,
                                            child: Text(
                                              '\$${totalLinea.toStringAsFixed(2)}',
                                              textAlign: TextAlign.right,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                          ),
                          const Divider(height: 24),
                          DropdownButtonFormField<String>(
                            initialValue: _metodoPago,
                            decoration: const InputDecoration(
                              labelText: 'Método de Pago (Ventas)',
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
                                setState(() => _metodoPago = val);
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Subtotal:'),
                              Text('\$${_subtotal.toStringAsFixed(2)}'),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total:',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '\$${_total.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: (_carrito.isEmpty || _cobrando)
                                  ? null
                                  : _finalizarVenta,
                              icon: const Icon(Icons.point_of_sale),
                              label: Text(
                                _cobrando ? 'Cobrando...' : 'Cobrar Venta',
                                style: const TextStyle(fontSize: 16),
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
        ],
      ),
    );
  }
}