import 'package:servicios_ya/core/network/api_client.dart';
import 'package:servicios_ya/features/solicitudes/data/oficio_model.dart';
import 'package:servicios_ya/features/solicitudes/data/solicitud_create_model.dart';
import 'package:servicios_ya/features/solicitudes/data/solicitudes_api.dart';

import 'solicitud_model.dart';

class SolicitudesRepository {
  final ApiClient _client;
  final SolicitudesApi _api;
  
  SolicitudesRepository(this._client, this._api);
  
  Future<List<Oficio>> fetchOficios() async {
    final res = await _client.dio.get('/api/oficios/');
    final data = res.data as List;
    return data.map((e) => Oficio.fromJson(e)).toList();
  }

  Future<void> crearSolicitud(SolicitudTrabajoCreateRequest req) async {
    print("Hola");
    print(req.toJson());
    final res = await _client.dio.post('/api/solicitudes/', data: req.toJson());
    print(res.data);
  }

  Future<SolicitudTrabajo> fetchSolicitudDetalle(int id) {
    return _api.getSolicitudDetalle(id);
  }
}
