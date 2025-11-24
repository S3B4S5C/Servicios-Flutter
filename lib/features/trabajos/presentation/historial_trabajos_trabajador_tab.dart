import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:servicios_ya/features/trabajos/data/historial_trabajos_providers.dart';
import 'package:servicios_ya/features/trabajos/data/historial_trabajo_model.dart';

class HistorialTrabajosTrabajadorTab extends ConsumerWidget {
  const HistorialTrabajosTrabajadorTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historialAsync = ref.watch(historialTrabajosProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(historialTrabajosProvider);
      },
      child: historialAsync.when(
        loading: () => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 200),
            Center(child: CircularProgressIndicator()),
          ],
        ),
        error: (error, _) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 200),
            Center(
              child: Text(
                'No se pudo cargar el historial.',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
        data: (items) {
          if (items.isEmpty) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 32),
                Center(
                  child: Text('Aún no tienes trabajos en tu historial.'),
                ),
              ],
            );
          }

          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final t = items[index];
              return _HistorialItemCard(trabajo: t);
            },
          );
        },
      ),
    );
  }
}

class _HistorialItemCard extends StatelessWidget {
  const _HistorialItemCard({required this.trabajo});

  final HistorialTrabajo trabajo;

  @override
  Widget build(BuildContext context) {
    final cal = trabajo.calificacion;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              trabajo.oficio,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Cliente: ${ trabajo.clienteEmail }',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text('Solicitud #${trabajo.solicitudId}'),
            const SizedBox(height: 4),
            Text('Fecha: ${trabajo.fechaLlegada}  Hora: ${trabajo.horaLlegada}'),
            const SizedBox(height: 4),
            Text('Estado: ${trabajo.estado}'),
            if (cal != null && cal > 0) ...[
              const SizedBox(height: 4),
              Row(
                children: List.generate(5, (i) {
                  final filled = i < cal;
                  return Icon(
                    filled ? Icons.star : Icons.star_border,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  );
                }),
              ),
            ],
            if (trabajo.comentario.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                trabajo.comentario,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
