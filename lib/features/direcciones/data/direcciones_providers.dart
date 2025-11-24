import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:servicios_ya/core/network/api_client.dart';
import 'package:servicios_ya/features/direcciones/data/direcciones_api.dart';
import 'package:servicios_ya/features/direcciones/data/direccion_model.dart';
import 'package:servicios_ya/features/direcciones/data/direcciones_repository.dart';

final direccionesRepositoryProvider =
    Provider<DireccionesRepository>((ref) {
  final apiClient = ApiClient(); // respeta tu implementación existente
  final api = DireccionesApi(apiClient);
  return DireccionesRepository(api);
});

final direccionesNotifierProvider =
    AsyncNotifierProvider<DireccionesNotifier, List<Direccion>>(
  DireccionesNotifier.new,
);

class DireccionesNotifier
    extends AsyncNotifier<List<Direccion>> {
  late final DireccionesRepository _repository;

  @override
  Future<List<Direccion>> build() async {
    _repository = ref.read(direccionesRepositoryProvider);
    return _repository.fetchDirecciones();
  }

  Future<void> reload() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      _repository.fetchDirecciones,
    );
  }

  Future<void> addNuevaDireccion({
    required String titulo,
    required double lat,
    required double lng,
    required String direccionFormateada,
    String? referencia,
    bool esPrincipal = false,
  }) async {
    final previous = state;

    state = await AsyncValue.guard(() async {
      final nueva = await _repository.addDireccion(
        titulo: titulo,
        lat: lat,
        lng: lng,
        direccionFormateada: direccionFormateada,
        referencia: referencia,
        esPrincipal: esPrincipal,
      );

      final lista = previous.value ?? <Direccion>[];
      return [...lista, nueva];
    });
  }

  Future<void> marcarPrincipal(Direccion direccion) async {
    final previous = state;
    final lista = state.value ?? <Direccion>[];

    state = AsyncValue.data([
      for (final d in lista)
        d.copyWith(esPrincipal: d.id == direccion.id),
    ]);

    final result = await AsyncValue.guard(
      () => _repository.setPrincipal(direccion),
    );

    if (result.hasError || result.value == null) {
      state = previous;
      return;
    }

    final actualizada = result.value!;

    state = AsyncValue.data([
      for (final d in lista)
        if (d.id == actualizada.id)
          actualizada
        else
          d.copyWith(esPrincipal: false),
    ]);
  }

  Future<void> eliminarDireccion(int id) async {
    final previous = state;
    final lista = state.value ?? <Direccion>[];

    state = AsyncValue.data(
      lista.where((d) => d.id != id).toList(),
    );

    final result =
        await AsyncValue.guard<void>(() => _repository.delete(id));

    if (result.hasError) {
      state = previous;
    }
  }
}
