import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String url =
      'https://cedis.aemretail.com/api/NotificacionEntregaFolios';

  static const String token =
      '6dce3c32-f380-40b5-8a3f-1a1091d068aa';

  static Future<Map<String, dynamic>> enviarNotificacion({
    required String tienda,
    required String mensaje,
    required String folios,
    required int entregado,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'tienda': tienda,
          'mensaje': mensaje,
          'folios': folios,
          'entregado': entregado,
        }),
      );

      return {
        'ok': response.statusCode >= 200 && response.statusCode < 300,
        'statusCode': response.statusCode,
        'body': response.body,
      };
    } catch (e) {
      return {
        'ok': false,
        'statusCode': 0,
        'body': e.toString(),
      };
    }
  }
}