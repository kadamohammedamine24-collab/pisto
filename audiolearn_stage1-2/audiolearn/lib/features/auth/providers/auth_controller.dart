import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

import '../../../core/errors/app_exception.dart';
import '../../../data/repositories/auth_repository.dart';

/// État d'une action d'authentification.
class AuthController extends StateNotifier<AsyncValue<void>> {
  AuthController(this._repo) : super(const AsyncData(null));

  final AuthRepository _repo;

  Future<bool> _run(Future<void> Function() action) async {
    state = const AsyncLoading();

    try {
      await action();

      if (mounted) {
        state = const AsyncData(null);
      }

      return true;
    } on AppException catch (e, st) {
      debugPrint('AUTH APP ERROR: ${e.message}');
      debugPrintStack(stackTrace: st);

      if (mounted) {
        state = AsyncError(e.message, st);
      }

      return false;
    } catch (e, st) {
      debugPrint('AUTH UNKNOWN ERROR: $e');
      debugPrintStack(stackTrace: st);

      if (mounted) {
        state = AsyncError(
          'Une erreur est survenue. Veuillez réessayer.',
          st,
        );
      }

      return false;
    }
  }

  Future<bool> signIn(String email, String password) {
    return _run(
      () => _repo.signIn(
        email: email,
        password: password,
      ),
    );
  }

  Future<bool> register(String name, String email, String password) {
    return _run(
      () => _repo.register(
        name: name,
        email: email,
        password: password,
      ),
    );
  }

  Future<bool> sendReset(String email) {
    return _run(
      () => _repo.sendPasswordReset(email),
    );
  }
}

final authControllerProvider =
    StateNotifierProvider.autoDispose<AuthController, AsyncValue<void>>(
  (ref) => AuthController(ref.watch(authRepositoryProvider)),
);
