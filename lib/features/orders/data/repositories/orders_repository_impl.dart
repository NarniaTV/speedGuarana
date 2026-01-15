import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:speed_guarana/core/constants/firebase_constants.dart';
import 'package:speed_guarana/core/errors/failures.dart';
import 'package:speed_guarana/features/orders/data/models/order_model.dart';
import 'package:speed_guarana/features/orders/domain/repositories/orders_repository.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  final FirebaseFirestore _firestore;

  OrdersRepositoryImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _ordersCollection =>
      _firestore.collection(FirebaseConstants.ordersCollection);

  @override
  Stream<List<OrderModel>> watchOrders({
    required String companyId,
    OrderStatus? status,
  }) {
    Query query = _ordersCollection
        .where('companyId', isEqualTo: companyId)
        .orderBy('createdAt', descending: true);

    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => OrderModel.fromFirestore(doc))
          .toList();
    });
  }

  @override
  Future<Either<Failure, List<OrderModel>>> getOrders({
    required String companyId,
    OrderStatus? status,
    String? userId,
  }) async {
    try {
      Query query = _ordersCollection
          .where('companyId', isEqualTo: companyId)
          .orderBy('createdAt', descending: true);

      if (status != null) {
        query = query.where('status', isEqualTo: status.name);
      }

      if (userId != null) {
        query = query.where('userId', isEqualTo: userId);
      }

      final snapshot = await query.get();
      final orders = snapshot.docs
          .map((doc) => OrderModel.fromFirestore(doc))
          .toList();

      return Right(orders);
    } catch (e) {
      return Left(ServerFailure('Erro ao buscar pedidos: $e'));
    }
  }

  @override
  Future<Either<Failure, OrderModel>> getOrderById(String orderId) async {
    try {
      final doc = await _ordersCollection.doc(orderId).get();

      if (!doc.exists) {
        return const Left(ServerFailure('Pedido não encontrado'));
      }

      return Right(OrderModel.fromFirestore(doc));
    } catch (e) {
      return Left(ServerFailure('Erro ao buscar pedido: $e'));
    }
  }

  @override
  Future<Either<Failure, OrderModel>> createOrder(OrderModel order) async {
    try {
      final docRef = await _ordersCollection.add(order.toFirestore());
      final doc = await docRef.get();
      return Right(OrderModel.fromFirestore(doc));
    } catch (e) {
      return Left(ServerFailure('Erro ao criar pedido: $e'));
    }
  }

  @override
  Future<Either<Failure, OrderModel>> updateOrderStatus(
    String orderId,
    OrderStatus newStatus,
  ) async {
    try {
      final updateData = {
        'status': newStatus.name,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (newStatus == OrderStatus.completed) {
        updateData['completedAt'] = FieldValue.serverTimestamp();
      }

      await _ordersCollection.doc(orderId).update(updateData);

      final doc = await _ordersCollection.doc(orderId).get();
      return Right(OrderModel.fromFirestore(doc));
    } catch (e) {
      return Left(ServerFailure('Erro ao atualizar status do pedido: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> cancelOrder(String orderId) async {
    try {
      await _ordersCollection.doc(orderId).update({
        'status': OrderStatus.cancelled.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Erro ao cancelar pedido: $e'));
    }
  }
}
