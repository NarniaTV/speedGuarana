import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:speed_guarana/core/constants/firebase_constants.dart';
import 'package:speed_guarana/core/errors/failures.dart';
import 'package:speed_guarana/features/auth/domain/repositories/auth_repository.dart';
import 'package:speed_guarana/shared/models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthRepositoryImpl({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<UserModel?> get authStateChanges {
    return _firebaseAuth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      
      try {
        final userDoc = await _firestore
            .collection(FirebaseConstants.usersCollection)
            .doc(user.uid)
            .get();
            
        if (!userDoc.exists) return null;
        
        return UserModel.fromFirestore(userDoc);
      } catch (e) {
        return null;
      }
    });
  }

  @override
  Future<Either<Failure, UserModel?>> getCurrentUser() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return const Right(null);

      final userDoc = await _firestore
          .collection(FirebaseConstants.usersCollection)
          .doc(user.uid)
          .get();

      if (!userDoc.exists) {
        return const Left(AuthFailure('Usuário não encontrado'));
      }

      return Right(UserModel.fromFirestore(userDoc));
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_getAuthErrorMessage(e.code)));
    } catch (e) {
      return Left(AuthFailure('Erro ao obter usuário: $e'));
    }
  }

  @override
  Future<Either<Failure, UserModel>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        return const Left(AuthFailure('Erro ao fazer login'));
      }

      final userDoc = await _firestore
          .collection(FirebaseConstants.usersCollection)
          .doc(credential.user!.uid)
          .get();

      if (!userDoc.exists) {
        return const Left(AuthFailure('Usuário não encontrado no sistema'));
      }

      return Right(UserModel.fromFirestore(userDoc));
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_getAuthErrorMessage(e.code)));
    } catch (e) {
      return Left(AuthFailure('Erro ao fazer login: $e'));
    }
  }

  @override
  Future<Either<Failure, UserModel>> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    required String companyId,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        return const Left(AuthFailure('Erro ao criar conta'));
      }

      final user = UserModel(
        id: credential.user!.uid,
        name: name,
        email: email,
        role: UserRole.client,
        companyId: companyId,
        isActive: true,
        createdAt: DateTime.now(),
        preferences: {},
      );

      await _firestore
          .collection(FirebaseConstants.usersCollection)
          .doc(user.id)
          .set(user.toJson());

      return Right(user);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_getAuthErrorMessage(e.code)));
    } catch (e) {
      return Left(AuthFailure('Erro ao criar conta: $e'));
    }
  }

  @override
  Future<Either<Failure, UserModel>> signInWithGoogle() async {
    // TODO: Implementar login com Google (requer configuração adicional)
    return const Left(
      AuthFailure('Login com Google não implementado ainda'),
    );
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await _firebaseAuth.signOut();
      return const Right(null);
    } catch (e) {
      return Left(AuthFailure('Erro ao fazer logout: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_getAuthErrorMessage(e.code)));
    } catch (e) {
      return Left(AuthFailure('Erro ao resetar senha: $e'));
    }
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Usuário não encontrado';
      case 'wrong-password':
        return 'Senha incorreta';
      case 'email-already-in-use':
        return 'Email já está em uso';
      case 'invalid-email':
        return 'Email inválido';
      case 'weak-password':
        return 'Senha muito fraca (mínimo 6 caracteres)';
      case 'user-disabled':
        return 'Usuário desabilitado';
      case 'too-many-requests':
        return 'Muitas tentativas. Tente novamente mais tarde';
      case 'operation-not-allowed':
        return 'Operação não permitida';
      default:
        return 'Erro de autenticação: $code';
    }
  }
}
