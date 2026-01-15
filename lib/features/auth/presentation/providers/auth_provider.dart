import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speed_guarana/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:speed_guarana/features/auth/domain/repositories/auth_repository.dart';
import 'package:speed_guarana/shared/models/user_model.dart';

// Provider do repository
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl();
});

// Provider do stream de autenticação
final authStateProvider = StreamProvider<UserModel?>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.authStateChanges;
});

// Provider do usuário atual
final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final repository = ref.watch(authRepositoryProvider);
  final result = await repository.getCurrentUser();
  return result.fold(
    (failure) => null,
    (user) => user,
  );
});

// Controller para ações de autenticação
final authControllerProvider = Provider<AuthController>((ref) {
  return AuthController(ref);
});

class AuthController {
  final Ref _ref;

  AuthController(this._ref);

  AuthRepository get _repository => _ref.read(authRepositoryProvider);

  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (email.isEmpty || password.isEmpty) {
      return AuthResult.failure('Email e senha são obrigatórios');
    }

    final result = await _repository.signInWithEmail(
      email: email,
      password: password,
    );

    return result.fold(
      (failure) => AuthResult.failure(failure.message),
      (user) => AuthResult.success(user),
    );
  }

  Future<AuthResult> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    required String companyId,
  }) async {
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      return AuthResult.failure('Todos os campos são obrigatórios');
    }

    if (password.length < 6) {
      return AuthResult.failure('A senha deve ter no mínimo 6 caracteres');
    }

    final result = await _repository.signUpWithEmail(
      name: name,
      email: email,
      password: password,
      companyId: companyId,
    );

    return result.fold(
      (failure) => AuthResult.failure(failure.message),
      (user) => AuthResult.success(user),
    );
  }

  Future<void> signOut() async {
    await _repository.signOut();
  }

  Future<bool> resetPassword(String email) async {
    if (email.isEmpty) {
      return false;
    }

    final result = await _repository.resetPassword(email);
    return result.isRight();
  }
}

class AuthResult {
  final bool isSuccess;
  final String? errorMessage;
  final UserModel? user;

  AuthResult._({
    required this.isSuccess,
    this.errorMessage,
    this.user,
  });

  factory AuthResult.success(UserModel user) {
    return AuthResult._(
      isSuccess: true,
      user: user,
    );
  }

  factory AuthResult.failure(String message) {
    return AuthResult._(
      isSuccess: false,
      errorMessage: message,
    );
  }
}
