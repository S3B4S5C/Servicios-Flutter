import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:servicios_ya/features/invitaciones/data/invitacion_models.dart';
import 'package:servicios_ya/features/invitaciones/data/invitaciones_providers.dart';

class InvitacionesPage extends ConsumerWidget {
  const InvitacionesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invitacionesAsync = ref.watch(invitacionesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Invitaciones')),
      body: invitacionesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => const Center(child: Text('Error al cargar invitaciones')),
        data: (lista) {
          // ✅ Solo ENVIADAS
          final enviadas = lista
              .where((i) => i.estado.toUpperCase() == 'ENVIADA')
              .toList();

          if (enviadas.isEmpty) {
            return const Center(
              child: Text('No tienes invitaciones por ahora.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: enviadas.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, index) => _InvitacionCard(invitacion: enviadas[index]),
          );
        },
      ),
    );
  }
}

class _InvitacionCard extends ConsumerWidget {
  const _InvitacionCard({required this.invitacion});

  final InvitacionTrabajo invitacion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = invitacion.estado.toUpperCase();
    final isEnviada = estado == 'ENVIADA';
    final isAceptada = estado == 'ACEPTADO';
    final isRechazada = estado == 'RECHAZADO';

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Solicitud #${invitacion.solicitud}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text('Estado: ${invitacion.estado}'),
            const SizedBox(height: 8),

            // ✅ En esta pantalla solo mostramos acciones si está ENVIADA
            if (isEnviada)
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        await ref.read(invitacionesProvider.notifier).aceptar(invitacion);
                        // Tras aceptar, desaparece de esta lista (ya no es ENVIADA)
                        ref.invalidate(invitacionesProvider);
                        ref.invalidate(currentSolicitudTrabajadorProvider);
                      },
                      child: const Text('Aceptar'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final motivo = await _pedirMotivo(context);
                        if (motivo != null && motivo.trim().isNotEmpty) {
                          await ref
                              .read(invitacionesProvider.notifier)
                              .rechazar(invitacion, motivo.trim());
                          // Tras rechazar, también deja de ser ENVIADA
                          ref.invalidate(invitacionesProvider);
                        }
                      },
                      child: const Text('Rechazar'),
                    ),
                  ),
                ],
              )
            else
              Text(
                isAceptada
                    ? 'Invitación aceptada'
                    : isRechazada
                        ? 'Invitación rechazada'
                        : 'Invitación procesada',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }

  Future<String?> _pedirMotivo(BuildContext context) async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Motivo de rechazo'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Escribe el motivo',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Enviar'),
          ),
        ],
      ),
    );
  }
}
