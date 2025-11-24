import 'package:dio/dio.dart';
import 'package:servicios_ya/core/network/api_client.dart';
import 'package:servicios_ya/features/chat/data/chat_models.dart';

class ChatApi {
  ChatApi(ApiClient client) : _dio = client.dio;
  final Dio _dio;

  Future<List<Mensaje>> fetchMensajes(int solicitudId) async {
    final res = await _dio.get('/api/mensajes/', queryParameters: {
      'solicitud_id': solicitudId,
    });
    return Mensaje.listFromResponse(res.data);
  }

  Future<Mensaje> enviarMensaje({
    required int solicitudId,
    required String texto,
  }) async {
    final res = await _dio.post('/api/mensajes/', data: {
      'solicitud_id': solicitudId,
      'texto': texto,
    });
    return Mensaje.fromJson(res.data as Map<String, dynamic>);
  }
}
