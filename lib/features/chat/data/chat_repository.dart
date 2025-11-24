import 'package:servicios_ya/features/chat/data/chat_api.dart';
import 'package:servicios_ya/features/chat/data/chat_models.dart';

class ChatRepository {
  ChatRepository(this._api);
  final ChatApi _api;

  Future<List<Mensaje>> getMensajes(int solicitudId) => _api.fetchMensajes(solicitudId);
  Future<Mensaje> sendMensaje(int solicitudId, String texto) =>
      _api.enviarMensaje(solicitudId: solicitudId, texto: texto);
}
