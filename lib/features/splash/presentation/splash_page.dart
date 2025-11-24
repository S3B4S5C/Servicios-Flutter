import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:servicios_ya/features/auth/data/auth_models.dart';
import 'package:servicios_ya/features/auth/data/auth_providers.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final repo = ref.read(authRepositoryProvider);
    final session = await repo.getSavedSession();

    if (!mounted) return;

    if (session == null) {
      context.go('/login');
      return;
    }

    switch (session.role) {
      case UserRole.cliente:
        context.go('/home-cliente');
        break;
      case UserRole.trabajador:
        context.go('/home-trabajador');
        break;
      case UserRole.admin:
        context.go('/admin-not-supported');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
