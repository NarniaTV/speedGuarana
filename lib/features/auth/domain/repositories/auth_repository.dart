import 'package:dartz/dartz.dart';
import 'package:speed_guarana/core/errors/failures.dart';
import 'package:speed_guarana/shared/models/user_model.dart';

abstract class AuthRepository {
  /// Stream do usuário autenticado
  Stream<UserModel?> get authStateChanges;
  
  /// Obter usuário atual
  Future<Either<Failure, UserModel?>> getCurrentUser();
  
  /// Login com email e senha
  Future<Either<Failure, UserModel>> signInWithEmail({
    required String email,
    required String password,
  });
  
  /// Registro com email e senha
  Future<Either<Failure, UserModel>> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    required String companyId,
  });
  
  /// Login com Google
  Future<Either<Failure, UserModel>> signInWithGoogle();
  
  /// Logout
  Future<Either<Failure, void>> signOut();
  
  /// Resetar senha
  Future<Either<Failure, void>> resetPassword(String email);
}
