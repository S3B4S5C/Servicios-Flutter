import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:servicios_ya/core/network/api_client.dart';
import 'package:servicios_ya/features/trabajos/data/trabajo_realizado_model.dart';
import 'package:servicios_ya/features/trabajos/data/trabajos_api.dart';
import 'package:servicios_ya/features/trabajos/data/trabajos_repository.dart';

final trabajosRepositoryProvider = Provider<TrabajosRepository>((ref) {
  final apiClient = ApiClient();
  final api = TrabajosApi(apiClient);
  return TrabajosRepository(api);
});

final trabajosAceptadosProvider =
    FutureProvider.autoDispose<List<TrabajoRealizado>>((ref) async {
  final repo = ref.watch(trabajosRepositoryProvider);
  return repo.getMisAceptados();
});
