import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:servicios_ya/features/direcciones/data/direcciones_providers.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:servicios_ya/features/auth/data/auth_providers.dart';
import 'package:servicios_ya/features/invitaciones/data/invitaciones_providers.dart';

import 'package:servicios_ya/features/trabajos/data/trabajos_providers.dart';
import 'package:servicios_ya/features/trabajos/data/trabajo_realizado_model.dart';

class HomeClientePage extends ConsumerWidget {
  const HomeClientePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trabajosAceptadosAsync = ref.watch(trabajosAceptadosProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio cliente'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authRepositoryProvider).logout();

              ref.invalidate(invitacionesProvider);
              ref.invalidate(currentSolicitudClienteProvider);
              ref.invalidate(currentSolicitudTrabajadorProvider);
              ref.invalidate(direccionesNotifierProvider);

              if (!context.mounted) return;
              context.go('/login');
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(currentSolicitudClienteProvider.future),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Bloque: Solicitud confirmada (HU 9)
                // Trabajos aceptados activos
                trabajosAceptadosAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (trabajos) {
                    final activos = trabajos
                        .where(
                          (t) =>
                              t.estado == 'ACEPTADO' ||
                              t.estado == 'EN_PROGRESO',
                        )
                        .toList();

                    if (activos.isEmpty) return const SizedBox.shrink();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: activos.map((t) {
                        final sol = t.solicitud;
                        final dir = sol.direccion;
                        final lat = double.tryParse(dir.latitud);
                        final lng = double.tryParse(dir.longitud);

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Servicio aceptado',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                Text('Servicio: ${sol.oficio.nombre}'),
                                const SizedBox(height: 4),
                                Text('Descripción: ${sol.descripcion}'),
                                const SizedBox(height: 4),
                                Text('Fecha: ${sol.fecha}  Hora: ${sol.hora}'),
                                const SizedBox(height: 8),
                                Text(
                                  'Dirección:',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.labelMedium,
                                ),
                                Text(dir.direccionFormateada),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: FilledButton(
                                        onPressed: () {
                                          context.push('/chat/${sol.id}');
                                        },
                                        child: const Text('Abrir chat'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    if (lat != null && lng != null)
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () {
                                            final uri = Uri.parse(
                                              'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
                                            );
                                            launchUrl(
                                              uri,
                                              mode: LaunchMode
                                                  .externalApplication,
                                            );
                                          },
                                          child: const Text('Ver en mapa'),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: FilledButton.tonal(
                                    onPressed: () async {
                                      await _showCompletarDialog(
                                        context,
                                        ref,
                                        trabajo: t,
                                      );
                                    },
                                    child: const Text('Marcar como finalizado'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),

                const SizedBox(height: 16),

                // Acciones principales cliente
                FilledButton.icon(
                  onPressed: () => context.push('/solicitudes/nueva'),
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Solicitar servicio'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => context.push('/direcciones'),
                  icon: const Icon(Icons.location_on_outlined),
                  label: const Text('Mis direcciones'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _showCompletarDialog(
  BuildContext context,
  WidgetRef ref, {
  required TrabajoRealizado trabajo,
}) async {
  int? selectedStars;
  final comentarioController = TextEditingController();

  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Finalizar servicio'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Opcional: califica el servicio'),
            const SizedBox(height: 8),
            StatefulBuilder(
              builder: (context, setState) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    final starIndex = i + 1;
                    final filled =
                        selectedStars != null && starIndex <= selectedStars!;
                    return IconButton(
                      icon: Icon(filled ? Icons.star : Icons.star_border),
                      onPressed: () {
                        setState(() {
                          selectedStars = starIndex;
                        });
                      },
                    );
                  }),
                );
              },
            ),
            TextField(
              controller: comentarioController,
              decoration: const InputDecoration(
                labelText: 'Comentario (opcional)',
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Finalizar'),
          ),
        ],
      );
    },
  );

  if (result != true) return;

  final repo = ref.read(trabajosRepositoryProvider);

  await repo.completar(
    trabajo.id,
    calificacion: selectedStars,
    comentario: comentarioController.text,
  );

  ref.invalidate(trabajosAceptadosProvider);
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Trabajo marcado como finalizado')),
  );
}
