import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:servicios_ya/features/chat/presentation/chat_page.dart';
import 'package:servicios_ya/features/invitaciones/presentation/invitaciones_page.dart';
import 'package:servicios_ya/features/splash/presentation/splash_page.dart';
import 'package:servicios_ya/features/auth/presentation/login_page.dart';
import 'package:servicios_ya/features/auth/presentation/register_page.dart';
import 'package:servicios_ya/features/home/presentation/home_cliente_page.dart';
import 'package:servicios_ya/features/home/presentation/home_trabajador_page.dart';
import 'package:servicios_ya/features/home/presentation/admin_not_supported_page.dart';
import 'package:servicios_ya/features/direcciones/presentation/direcciones_page.dart';
import 'package:servicios_ya/features/map/presentation/location_picker_page.dart';
import 'package:servicios_ya/features/solicitudes/presentation/crear_solicitud_page.dart';

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
        GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
        GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
        GoRoute(
          path: '/home-cliente',
          builder: (_, __) => const HomeClientePage(),
        ),
        GoRoute(
          path: '/home-trabajador',
          builder: (_, __) => const HomeTrabajadorPage(),
        ),
        GoRoute(
          path: '/admin-not-supported',
          builder: (_, __) => const AdminNotSupportedPage(),
        ),
        GoRoute(
          path: '/direcciones',
          builder: (context, state) => const DireccionesPage(),
        ),
        GoRoute(
          path: '/map/pick-location',
          builder: (context, state) => const LocationPickerPage(),
        ),
        GoRoute(
          path: '/solicitudes/nueva',
          builder: (context, state) => const CrearSolicitudPage(),
        ),
        GoRoute(
          path: '/invitaciones',
          builder: (context, state) => const InvitacionesPage(),
        ),
        GoRoute(
          path: '/chat/:solicitudId',
          builder: (context, state) {
            final idStr = state.pathParameters['solicitudId']!;
            final solicitudId = int.tryParse(idStr) ?? 0;
            return ChatPage(solicitudId: solicitudId);
          },
        ),
      ],
    );

    return MaterialApp.router(
      title: 'Servicios Ya',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.red,
        scaffoldBackgroundColor: Colors.grey[50],
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
      routerConfig: router,
    );
  }
}
