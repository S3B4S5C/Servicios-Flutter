import 'package:servicios_ya/features/invitaciones/data/invitacion_models.dart';
import 'package:servicios_ya/features/invitaciones/data/invitaciones_api.dart';

class InvitacionesRepository {
  InvitacionesRepository(this._api);

  final InvitacionesApi _api;

  Future<List<InvitacionTrabajo>> fetchInvitaciones() {
    return _api.getInvitaciones();
  }

  Future<void> aceptar(int id) {
    return _api.aceptarInvitacion(id);
  }

  Future<void> rechazar(int id, String motivo) {
    return _api.rechazarInvitacion(id, motivo);
  }
}
