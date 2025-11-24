import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:servicios_ya/features/auth/data/auth_providers.dart';
import 'package:servicios_ya/features/direcciones/data/direcciones_providers.dart';
import 'package:servicios_ya/features/invitaciones/data/invitaciones_providers.dart';
import 'package:servicios_ya/features/trabajos/presentation/historial_trabajos_trabajador_tab.dart';

class HomeTrabajadorPage extends ConsumerStatefulWidget {
  const HomeTrabajadorPage({super.key});

  @override
  ConsumerState<HomeTrabajadorPage> createState() => _HomeTrabajadorPageState();
}

class _HomeTrabajadorPageState extends ConsumerState<HomeTrabajadorPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final titles = ['Inicio técnico', 'Historial', 'Perfil'];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_currentIndex]),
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
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _InicioTab(ref: ref),
          const HistorialTrabajosTrabajadorTab(),
          const _PerfilTab(),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            selectedIcon: Icon(Icons.history_toggle_off),
            label: 'Historial',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

class _InicioTab extends StatelessWidget {
  const _InicioTab({required this.ref});

  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final solicitudActualAsync = ref.watch(currentSolicitudTrabajadorProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(invitacionesProvider); // fuerza recarga de invitaciones
        await ref.refresh(currentSolicitudTrabajadorProvider.future);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            solicitudActualAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (solicitud) {
                if (solicitud == null) {
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No tienes una solicitud aceptada actualmente.',
                      ),
                    ),
                  );
                }

                final dir = solicitud.direccion;
                final lat = double.tryParse(dir.latitud);
                final lng = double.tryParse(dir.longitud);

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Solicitud actual',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text('Servicio: ${solicitud.oficio.nombre}'),
                        const SizedBox(height: 4),
                        Text('Descripción: ${solicitud.descripcion}'),
                        const SizedBox(height: 4),
                        Text(
                          'Fecha: ${solicitud.fecha}  Hora: ${solicitud.hora}',
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Dirección:',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        Text(dir.direccionFormateada),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton(
                                onPressed: () {
                                  context.push('/chat/${solicitud.id}');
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
                                      mode: LaunchMode.externalApplication,
                                    );
                                  },
                                  child: const Text('Abrir en Google Maps'),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => context.push('/invitaciones'),
              icon: const Icon(Icons.mail_outline),
              label: const Text('Ver invitaciones'),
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
    );
  }
}

/// TAB 2 - Perfil (simple, solo muestra datos básicos del usuario)
class _PerfilTab extends ConsumerWidget {
  const _PerfilTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(authSessionProvider);

    return sessionAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => const Center(
        child: Text(
          'No se pudo cargar la sesión.',
          style: TextStyle(color: Colors.red),
        ),
      ),
      data: (session) {
        final user = session?.user;

        if (user == null) {
          return const Center(child: Text('No hay sesión activa.'));
        }

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Perfil', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              Text('Nombre: ${user.nombre} ${user.apellido}'),
              const SizedBox(height: 4),
              Text('Email: ${user.email}'),
              const SizedBox(height: 4),
              Text('Usuario: ${user.username}'),
              const SizedBox(height: 24),
              const Text(
                'Próximamente podrás editar tus datos desde aquí.',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        );
      },
    );
  }
}
