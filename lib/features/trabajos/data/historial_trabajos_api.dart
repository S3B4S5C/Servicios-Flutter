import 'package:servicios_ya/core/network/api_client.dart';
import 'package:servicios_ya/features/trabajos/data/historial_trabajo_model.dart';

class HistorialTrabajosApi {
  HistorialTrabajosApi(this._client);

  final ApiClient _client;

  Future<List<HistorialTrabajo>> fetchHistorial() async {
    final res = await _client.dio.get('/api/trabajos/historial/');
    final data = res.data as List<dynamic>;
    return data
        .map((e) => HistorialTrabajo.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
