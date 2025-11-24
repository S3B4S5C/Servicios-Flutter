import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:servicios_ya/features/auth/data/auth_repository.dart';
import 'package:servicios_ya/features/auth/data/auth_models.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authSessionProvider = FutureProvider<LoginResponse?>((ref) async {
  final repo = ref.watch(authRepositoryProvider);
  return repo.getSavedSession();
});
