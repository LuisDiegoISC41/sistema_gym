class MovimientoReporteModel{
  final DateTime fecha;
  final String tipo;
  final String referencia;
  final String metodoPago;
  final double monto;

  const MovimientoReporteModel({
    required this.fecha,
    required this.tipo,
    required this.referencia,
    required this.metodoPago,
    required this.monto,
  });

  factory MovimientoReporteModel.fromJson(Map<String, dynamic> json){
    return MovimientoReporteModel(
      fecha:DateTime.parse(json['Fecha'] ?? json['fecha'] ?? DateTime.now().toString()),
      tipo:json['tipo'].toString(),
      referencia:json['referencia'].toString(), 
      metodoPago:(json['metodoPago'] ?? json['MetodoPago']).toString(),
      monto: ((json['monto'] ?? 0)as num ).toDouble(),
    );
  }
}