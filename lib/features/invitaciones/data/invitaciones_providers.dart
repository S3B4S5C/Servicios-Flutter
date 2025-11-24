import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:servicios_ya/features/invitaciones/data/invitacion_models.dart';
import 'package:servicios_ya/features/invitaciones/data/invitaciones_repository.dart';
import 'package:servicios_ya/features/solicitudes/data/solicitud_model.dart';
import 'package:servicios_ya/features/solicitudes/data/solicitudes_providers.dart';
import 'package:servicios_ya/core/network/api_client.dart';
import 'package:servicios_ya/features/invitaciones/data/invitaciones_api.dart';

final invitacionesRepositoryProvider = Provider<InvitacionesRepository>((ref) {
  final apiClient = ApiClient();
  final api = InvitacionesApi(apiClient);
  return InvitacionesRepository(api);
});

class InvitacionesNotifier
    extends StateNotifier<AsyncValue<List<InvitacionTrabajo>>> {
  InvitacionesNotifier(this._repository) : super(const AsyncValue.loading()) {
    load();
  }

  final InvitacionesRepository _repository;

  Future<void> load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_repository.fetchInvitaciones);
  }

  Future<void> aceptar(InvitacionTrabajo inv) async {
    final previous = state;
    state = const AsyncValue.loading();

    final result = await AsyncValue.guard(() => _repository.aceptar(inv.id));

    if (result.hasError) {
      state = previous;
      return;
    }

    await load();
  }

  Future<void> rechazar(InvitacionTrabajo inv, String motivo) async {
    final previous = state;
    state = const AsyncValue.loading();

    final result = await AsyncValue.guard(
      () => _repository.rechazar(inv.id, motivo),
    );

    if (result.hasError) {
      state = previous;
      return;
    }

    await load();
  }
}

final invitacionesProvider =
    StateNotifierProvider.autoDispose<
      InvitacionesNotifier,
      AsyncValue<List<InvitacionTrabajo>>
    >((ref) {
      final repo = ref.watch(invitacionesRepositoryProvider);
      return InvitacionesNotifier(repo);
    });

final currentSolicitudTrabajadorProvider = FutureProvider<SolicitudTrabajo?>((ref) async {
  final invState = ref.watch(invitacionesProvider);

  if (invState.isLoading) return null;
  if (invState.hasError) {
    print('[currentSolicitud] invitaciones error: ${invState.error}');
    return null;
  }

  final invitaciones = invState.value ?? const <InvitacionTrabajo>[];

  InvitacionTrabajo? aceptada;
  // toma la más reciente primero
  for (final inv in invitaciones.reversed) {
    final estado = inv.estado.trim().toUpperCase();
    if (estado == 'ACEPTADO' || estado == 'ACEPTADA' || 
        estado == 'CONFIRMADO' || estado == 'CONFIRMADA' ||
        estado.startsWith('ACEPT')) {
      aceptada = inv;
      break;
    }
  }
  if (aceptada == null) return null;

  final solicitudesRepo = ref.watch(solicitudesRepositoryProvider);
  return solicitudesRepo.fetchSolicitudDetalle(aceptada.solicitud);
});

class SolicitudConfirmadaCliente {
  final SolicitudTrabajo solicitud;
  final InvitacionTrabajo invitacion;

  SolicitudConfirmadaCliente({
    required this.solicitud,
    required this.invitacion,
  });
}

final currentSolicitudClienteProvider =
    FutureProvider<SolicitudConfirmadaCliente?>((ref) async {
      final invitacionesState = ref.watch(invitacionesProvider);

      if (invitacionesState.isLoading || invitacionesState.hasError) {
        return null;
      }

      final invitaciones = invitacionesState.value ?? <InvitacionTrabajo>[];

      // Tomar la última invitación aceptada (por id)
      InvitacionTrabajo? aceptada;
      for (final inv in invitaciones.reversed) {
        if (inv.estado.toUpperCase() == 'ACEPTADO') {
          aceptada = inv;
          break;
        }
      }
      if (aceptada == null) return null;

      final solicitudesRepo = ref.watch(solicitudesRepositoryProvider);
      final solicitud = await solicitudesRepo.fetchSolicitudDetalle(
        aceptada.solicitud,
      );

      return SolicitudConfirmadaCliente(
        solicitud: solicitud,
        invitacion: aceptada,
      );
    });
