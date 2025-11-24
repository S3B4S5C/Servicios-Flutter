import 'package:servicios_ya/core/network/api_client.dart';
import 'package:servicios_ya/features/trabajos/data/trabajo_realizado_model.dart';

class TrabajosApi {
  TrabajosApi(this._client);

  final ApiClient _client;

  Future<List<TrabajoRealizado>> getMisTrabajosAceptados() async {
    final res = await _client.dio.get('/api/solicitudes/aceptadas/');
    final data = res.data as List<dynamic>;
    return data
        .map((e) => TrabajoRealizado.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<TrabajoRealizado> completarTrabajo({
    required int trabajoId,
    int? calificacion,
    String? comentario,
  }) async {
    final body = <String, dynamic>{};
    if (calificacion != null) body['calificacion'] = calificacion;
    if (comentario != null && comentario.isNotEmpty) {
      body['comentario'] = comentario;
    }

    final res = await _client.dio.post(
      '/api/trabajos/$trabajoId/completar/',
      data: body,
    );
    return TrabajoRealizado.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> cancelarSolicitud({
    required int solicitudId,
    required String motivo,
  }) async {
    await _client.dio.post(
      '/api/solicitudes/$solicitudId/cancelar/',
      data: {'motivo': motivo},
    );
  }
}
