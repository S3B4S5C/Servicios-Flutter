import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:servicios_ya/core/network/api_client.dart';
import 'package:servicios_ya/core/network/dio_error_mapper.dart';
import 'package:servicios_ya/features/solicitudes/data/oficio_model.dart';
import 'package:servicios_ya/features/solicitudes/data/solicitud_create_model.dart';
import 'package:servicios_ya/features/solicitudes/data/solicitudes_api.dart';
import 'package:servicios_ya/features/solicitudes/data/solicitudes_repository.dart';

final solicitudesRepositoryProvider =
    Provider<SolicitudesRepository>((ref) {
  final client = ApiClient();
  final api = SolicitudesApi(client);
  return SolicitudesRepository(client, api);
});

final oficiosProvider = FutureProvider<List<Oficio>>((ref) async {
  final repo = ref.watch(solicitudesRepositoryProvider);
  return repo.fetchOficios();
});

class CrearSolicitudNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {
  }

  Future<void> crear(SolicitudTrabajoCreateRequest req) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(solicitudesRepositoryProvider);
      await repo.crearSolicitud(req);
      state = const AsyncValue.data(null);
    } on DioException catch (e, st) {
      final msg = mapDioErrorToMessage(e);
      state = AsyncError(msg, st);
    }
     catch (e, st) {
      state = const AsyncError(
        'Ocurrió un error inesperado al crear la solicitud.',
        StackTrace.empty,
      );
    }
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}

final crearSolicitudProvider =
    AsyncNotifierProvider<CrearSolicitudNotifier, void>(
  CrearSolicitudNotifier.new,
);
