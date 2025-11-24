import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:servicios_ya/core/network/api_client.dart';
import 'package:servicios_ya/features/chat/data/chat_api.dart';
import 'package:servicios_ya/features/chat/data/chat_models.dart';
import 'package:servicios_ya/features/chat/data/chat_repository.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final api = ChatApi(ApiClient()); // respeta tu ApiClient singleton
  return ChatRepository(api);
});

/// Lista de mensajes por solicitud
final chatMensajesProvider =
    FutureProvider.family<List<Mensaje>, int>((ref, solicitudId) async {
  final repo = ref.read(chatRepositoryProvider);
  return repo.getMensajes(solicitudId);
});
