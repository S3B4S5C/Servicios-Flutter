import 'package:servicios_ya/core/network/api_client.dart';
import 'package:servicios_ya/features/solicitudes/data/solicitud_model.dart';

class SolicitudesApi {
  SolicitudesApi(this._client);

  final ApiClient _client;

  Future<SolicitudTrabajo> getSolicitudDetalle(int id) async {
    final res = await _client.dio.get('/api/solicitudes/$id/');
    return SolicitudTrabajo.fromJson(res.data as Map<String, dynamic>);
  }
}
