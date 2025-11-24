import 'package:servicios_ya/features/trabajos/data/trabajo_realizado_model.dart';
import 'package:servicios_ya/features/trabajos/data/trabajos_api.dart';

class TrabajosRepository {
  TrabajosRepository(this._api);
  final TrabajosApi _api;

  Future<List<TrabajoRealizado>> getMisAceptados() =>
      _api.getMisTrabajosAceptados();

  Future<TrabajoRealizado> completar(
    int trabajoId, {
    int? calificacion,
    String? comentario,
  }) =>
      _api.completarTrabajo(
        trabajoId: trabajoId,
        calificacion: calificacion,
        comentario: comentario,
      );

  Future<void> cancelar(int solicitudId, String motivo) =>
      _api.cancelarSolicitud(solicitudId: solicitudId, motivo: motivo);
}
