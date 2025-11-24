import 'package:servicios_ya/features/trabajos/data/historial_trabajo_model.dart';
import 'package:servicios_ya/features/trabajos/data/historial_trabajos_api.dart';

class HistorialTrabajosRepository {
  HistorialTrabajosRepository(this._api);

  final HistorialTrabajosApi _api;

  Future<List<HistorialTrabajo>> fetchHistorial() {
    return _api.fetchHistorial();
  }
}
