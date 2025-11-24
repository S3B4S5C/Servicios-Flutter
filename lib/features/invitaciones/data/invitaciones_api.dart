import 'package:dio/dio.dart';
import 'package:servicios_ya/core/network/api_client.dart';
import 'package:servicios_ya/features/invitaciones/data/invitacion_models.dart';

class InvitacionesApi {
  InvitacionesApi(this._client);

  final ApiClient _client;

  Future<List<InvitacionTrabajo>> getInvitaciones() async {
    final res = await _client.dio.get('/api/invitaciones/');
    final data = res.data as List<dynamic>;
    return data
        .map((e) => InvitacionTrabajo.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> aceptarInvitacion(int id) async {
    try {
      final res = await _client.dio.post('/api/invitaciones/$id/aceptar/');

      // Éxito esperado: statusCode 200
      final data = res.data as Map<String, dynamic>;
      print('DEBUG INV ÉXITO: ${data['detail']}');
      // Si quieres, procesas data['solicitud']
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final body = e.response?.data;
      // body debería ser Map<String, dynamic> con "detail"
      final detail = body is Map<String, dynamic> ? body['detail'] : body;

      print('DEBUG INV ERROR: $status $detail');

      throw Exception(
        'No se pudo aceptar la invitación: ${detail ?? 'Error inesperado'}',
      );
    }
  }

  Future<void> rechazarInvitacion(int id, String motivo) async {
    await _client.dio.post(
      '/api/invitaciones/$id/rechazar/',
      data: {'motivo': motivo},
    );
  }
}
