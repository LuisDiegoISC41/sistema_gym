import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ApiException implements Exception{
  final String message;
  final int? statusCode;

  ApiException(this.message,{this.statusCode});
  @override
  String toString()=> message;
}

class ApiClient{
  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Map<String, String> get _headers => const{
    'Content-Type':'application/json',
    'Accept': 'application/json'
  };

  Future<dynamic> get(String path, {Map<String, String>? queryParams}) async{
    final uri=Uri.parse('${ApiConfig.baseUrl}$path').replace(
      queryParameters: queryParams?.isEmpty == true ? null :queryParams,
    );
    final response =
      await _client.get(uri, headers:_headers).timeout(ApiConfig.timeout);
    return _procesarRespuesta(response);
  }

  Future<dynamic> post(String path, Map<String,dynamic> body) async{
    final uri=Uri.parse('${ApiConfig.baseUrl}$path');
    final response = await _client
      .post(uri, headers:_headers, body: jsonEncode(body));
    return _procesarRespuesta(response);
  }

  dynamic _procesarRespuesta(http.Response response){
    final cuerpo =response.body.isNotEmpty ? jsonDecode(response.body):null;

    if(response.statusCode >= 200 && response.statusCode < 300){
      return cuerpo;
    } else {
      throw ApiException('Error en la solicitud', statusCode: response.statusCode);
    }

    final mensajeErro =(cuerpo is Map && cuerpo['error'] !=null)
      ? cuerpo['error'].toString()
      : 'Error del servudor (${response.statusCode})';
  }
}