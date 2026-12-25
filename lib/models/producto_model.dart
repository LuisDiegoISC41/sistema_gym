class ProductoModel{
  final String id;
  final String? codigoBarra;
  final String nombre;
  final String categoria;
  final double precioVenta;
  final int cantidadStock;
  final int stockMinimo;
  final bool activo; 

  const ProductoModel({
    required this.id,
    this.codigoBarra,
    required this.nombre,
    required this.categoria,
    required this.precioVenta,
    required this.cantidadStock,
    required this.stockMinimo,
    required this.activo,
  });

  factory ProductoModel.fromJson(Map<String, dynamic> json) {
    return ProductoModel(
      id: (json['ID_Producto'] ?? json['id']).toString(),
      codigoBarra: (json['Codigo_Barra'] ?? json['codigoBarra'])?.toString(),
      nombre: (json['Nombre'] ?? json['nombre'] ?? '').toString(),
      categoria: (json['Categoria'] ?? json['categoria'] ?? 'Otros').toString(),
      precioVenta: ((json['Precio_Venta'] ?? json['precioVenta'] ?? 0) as num)
          .toDouble(),
      cantidadStock:
          ((json['Cantidad_Stock'] ?? json['cantidadStock'] ?? 0) as num)
              .toInt(),
      stockMinimo: ((json['Stock_Minimo'] ?? json['stockMinimo'] ?? 5) as num)
          .toInt(),
      activo: (json['Activo'] ?? json['activo'] ?? true) == true,
    );
  }

  bool get agotado => cantidadStock <= 0;
  bool get stockBajo => !agotado && cantidadStock <= stockMinimo;
}


