import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:servicios_ya/core/network/api_client.dart';
import 'package:servicios_ya/features/trabajos/data/historial_trabajo_model.dart';
import 'package:servicios_ya/features/trabajos/data/historial_trabajos_api.dart';
import 'package:servicios_ya/features/trabajos/data/historial_trabajos_repository.dart';

final historialTrabajosRepositoryProvider =
    Provider<HistorialTrabajosRepository>((ref) {
  final apiClient = ApiClient();
  final api = HistorialTrabajosApi(apiClient);
  return HistorialTrabajosRepository(api);
});

final historialTrabajosProvider =
    FutureProvider.autoDispose<List<HistorialTrabajo>>((ref) async {
  final repo = ref.watch(historialTrabajosRepositoryProvider);
  return repo.fetchHistorial();
});
