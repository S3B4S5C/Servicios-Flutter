import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:servicios_ya/features/direcciones/data/direccion_model.dart';
import 'package:servicios_ya/features/direcciones/data/direcciones_providers.dart';
import 'package:servicios_ya/features/map/presentation/location_picker_page.dart';

class DireccionesPage extends ConsumerWidget {
  const DireccionesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Escuchamos el AsyncNotifierProvider definido en direcciones_providers.dart
    final direccionesAsync = ref.watch(direccionesNotifierProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis direcciones'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () async {
                  final result = await context.push<LocationPickerResult>(
                    '/map/pick-location',
                  );
                  if (result != null) {
                    await ref
                        .read(direccionesNotifierProvider.notifier)
                        .addNuevaDireccion(
                          titulo: result.titulo,
                          lat: result.latitud,
                          lng: result.longitud,
                          direccionFormateada:
                              result.direccionFormateada,
                          referencia: result.referencia,
                        );
                  }
                },
                icon: const Icon(Icons.add_location_alt_outlined),
                label: const Text('Agregar nueva dirección'),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: direccionesAsync.when(
                data: (items) {
                  if (items.isEmpty) {
                    return const Center(
                      child: Text(
                        'Aún no tienes direcciones guardadas.\nAgrega una para solicitar servicios.',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final d = items[index];
                      return _DireccionCard(direccion: d);
                    },
                  );
                },
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'No se pudieron cargar las direcciones.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      e.toString(),
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: colorScheme.error),
                    ),
                    const SizedBox(height: 8),
                    FilledButton.tonal(
                      onPressed: () => ref
                          .read(direccionesNotifierProvider.notifier)
                          .reload(),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DireccionCard extends ConsumerWidget {
  const _DireccionCard({required this.direccion});

  final Direccion direccion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPrincipal = direccion.esPrincipal;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isPrincipal
              ? colorScheme.primary
              : colorScheme.outlineVariant,
          width: isPrincipal ? 1.2 : 0.6,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(
              isPrincipal
                  ? Icons.home_filled
                  : Icons.location_on_outlined,
              color:
                  isPrincipal ? colorScheme.primary : colorScheme.outline,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        direccion.titulo,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      if (isPrincipal) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color:
                                colorScheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Principal',
                            style: TextStyle(
                              color: colorScheme.primary,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    direccion.direccionFormateada,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (direccion.referencia.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      direccion.referencia,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: colorScheme.outline),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              children: [
                if (!isPrincipal)
                  IconButton(
                    tooltip: 'Marcar como principal',
                    icon: const Icon(Icons.star_border),
                    onPressed: () {
                      ref
                          .read(
                              direccionesNotifierProvider.notifier)
                          .marcarPrincipal(direccion);
                    },
                  ),
                IconButton(
                  tooltip: 'Eliminar',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Eliminar dirección'),
                        content: const Text(
                          '¿Seguro que deseas eliminar esta dirección?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(context, false),
                            child: const Text('Cancelar'),
                          ),
                          FilledButton(
                            onPressed: () =>
                                Navigator.pop(context, true),
                            child: const Text('Eliminar'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await ref
                          .read(direccionesNotifierProvider.notifier)
                          .eliminarDireccion(direccion.id);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
