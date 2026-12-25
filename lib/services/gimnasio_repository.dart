import '../models/movimiento_reporte_model.dart';
import '../models/producto_model.dart';
import 'api_client.dart';

class GymRepository{
  final ApiClient _api;
  GymRepository({ApiClient? api}) : _api = api ?? ApiClient();
  Future<List<ProductoModel>> obtenerProductos({
    String? categoria,
    String? busqueda,
  }) async{
    final params = <String, String>{};

    if(categoria !=null && categoria.isNotEmpty && categoria != 'Todas'){
      params['categoria'] = categoria;
    }

    if(busqueda !=null && busqueda.trim().isNotEmpty){
      params['busqueda'] = busqueda.trim();
    }
    
    final data = await _api.get('/productos', queryParams: params);
    final lista = (data as List).cast<Map<String, dynamic>>();
    return lista.map(ProductoModel.fromJson).toList();
  }

  Future<String> registrarVenta({
    required String usuarioId,
    required String metodoPago,
    required List <Map<String, Object>> detalles,
  }) async{
    final res = await _api.post('/ventas',{
      'Usuario_id': usuarioId,
      'Metodo_Pago': metodoPago,
      'detalles': detalles,
    });
    return (res is Map && res['folio']!=null)
      ? res['folio'].toString()
      : 'Venta-OK';
  }

  Future<List<MovimientoReporteModel>> obtenerMovimientosReporte({
    required DateTime desde,
    required DateTime hasta,
    String? tipo,
    String? metodoPago,
  }) async {
    String fmt(DateTime d)=>
      '${d.year.toString().padLeft(4,'0')}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';

    final params = <String, String>{
      'desde': fmt(desde),
      'hasta': fmt(hasta),

      if(tipo !=null && tipo!='Todos') 'tipo':tipo,
      if(metodoPago !=null && metodoPago !='Todos') 'metodo_pago':metodoPago,
    };

    final data = await _api.get('/movimientos', queryParams: params);
    final lista = (data as List).cast<Map<String, dynamic>>();  
    return lista.map(MovimientoReporteModel.fromJson).toList();
  } 
}
