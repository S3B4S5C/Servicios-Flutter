import 'package:servicios_ya/features/direcciones/data/direccion_model.dart';
import 'package:servicios_ya/features/direcciones/data/direcciones_api.dart';

class DireccionesRepository {
  DireccionesRepository(this._api);

  final DireccionesApi _api;

  Future<List<Direccion>> fetchDirecciones() => _api.getDirecciones();

  Future<Direccion> addDireccion({
    required String titulo,
    required double lat,
    required double lng,
    required String direccionFormateada,
    String? referencia,
    bool esPrincipal = false,
  }) {
    final d = Direccion(
      id: 0,
      titulo: titulo,
      latitud: _formatCoord(lat),
      longitud: _formatCoord(lng),
      direccionFormateada: direccionFormateada,
      referencia: referencia?.trim().isNotEmpty == true ? referencia!.trim() : '',
      esPrincipal: esPrincipal,
    );

    return _api.createDireccion(d);
  }

  Future<Direccion> setPrincipal(Direccion d) {
    return _api.updateDireccion(d.id, {'es_principal': true});
  }

  Future<void> delete(int id) => _api.deleteDireccion(id);
}

String _formatCoord(double value) {
  return value.toStringAsFixed(6);
}
