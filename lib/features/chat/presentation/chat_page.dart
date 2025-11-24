import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:servicios_ya/features/auth/data/auth_providers.dart';
import 'package:servicios_ya/features/chat/data/chat_models.dart';
import 'package:servicios_ya/features/chat/data/chat_providers.dart';
import 'package:servicios_ya/features/chat/data/chat_repository.dart';

class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({super.key, required this.solicitudId});
  final int solicitudId;

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _controller = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollCtrl.hasClients) return;
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionProvider).value;
    final myUserId = session?.user.id;

    final mensajesAsync = ref.watch(chatMensajesProvider(widget.solicitudId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat de la solicitud'),
        leading: BackButton(onPressed: () => context.pop()),
        actions: [
          IconButton(
            tooltip: 'Recargar',
            onPressed: () {
              ref.refresh(chatMensajesProvider(widget.solicitudId));
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: mensajesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => const Center(child: Text('No se pudo cargar el chat')),
              data: (mensajes) {
                // autoscroll al renderizar
                _scrollToBottom();
                if (mensajes.isEmpty) {
                  return const Center(child: Text('Aún no hay mensajes.'));
                }
                return ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.all(12),
                  itemCount: mensajes.length,
                  itemBuilder: (_, i) {
                    final m = mensajes[i];
                    final isMine = (myUserId != null) && (m.remitenteId == myUserId);
                    return _MessageBubble(mensaje: m, isMine: isMine);
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Escribe un mensaje...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    icon: const Icon(Icons.send),
                    label: const Text('Enviar'),
                    onPressed: () async {
                      final txt = _controller.text.trim();
                      if (txt.isEmpty) return;

                      try {
                        await ref.read(chatRepositoryProvider).sendMensaje(
                              widget.solicitudId,
                              txt,
                            );
                        _controller.clear();
                        // invalida y vuelve a pedir
                        ref.invalidate(chatMensajesProvider(widget.solicitudId));
                        _scrollToBottom();
                      } catch (_) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('No se pudo enviar el mensaje')),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.mensaje, required this.isMine});
  final Mensaje mensaje;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final bg = isMine
        ? Theme.of(context).colorScheme.primaryContainer
        : Theme.of(context).colorScheme.surfaceVariant;
    final fg = isMine
        ? Theme.of(context).colorScheme.onPrimaryContainer
        : Theme.of(context).colorScheme.onSurfaceVariant;

    final ts = '${mensaje.fecha} ${mensaje.hora}';

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              '${mensaje.remitenteNombre} ${mensaje.remitenteApellido}',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 4),
            Text(mensaje.texto, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: fg)),
            const SizedBox(height: 4),
            Text(ts, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
