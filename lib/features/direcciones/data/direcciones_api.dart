import 'package:dio/dio.dart';
import 'package:servicios_ya/core/network/api_client.dart';
import 'package:servicios_ya/features/direcciones/data/direccion_model.dart';

class DireccionesApi {
  DireccionesApi(this._client);

  final ApiClient _client;

  Future<List<Direccion>> getDirecciones() async {
    final res = await _client.dio.get('/api/direcciones/');
    final data = res.data as List;
    return data.map((e) => Direccion.fromJson(e)).toList();
  }

  Future<Direccion> createDireccion(Direccion direccion) async {
    print(direccion.toJson());
    final res = await _client.dio.post(
      '/api/direcciones/',
      data: direccion.toJson(),
    );
    return Direccion.fromJson(res.data);
  }

  Future<Direccion> updateDireccion(int id, Map<String, dynamic> data) async {
    final res =
        await _client.dio.patch('/api/direcciones/$id/', data: data);
    return Direccion.fromJson(res.data);
  }

  Future<void> deleteDireccion(int id) async {
    await _client.dio.delete('/api/direcciones/$id/');
  }
}
