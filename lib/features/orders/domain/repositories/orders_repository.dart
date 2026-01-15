import 'package:dartz/dartz.dart';
import 'package:speed_guarana/core/errors/failures.dart';
import 'package:speed_guarana/features/orders/data/models/order_model.dart';

abstract class OrdersRepository {
  /// Stream de pedidos
  Stream<List<OrderModel>> watchOrders({
    required String companyId,
    OrderStatus? status,
  });
  
  /// Obter todos os pedidos
  Future<Either<Failure, List<OrderModel>>> getOrders({
    required String companyId,
    OrderStatus? status,
    String? userId,
  });
  
  /// Obter pedido por ID
  Future<Either<Failure, OrderModel>> getOrderById(String orderId);
  
  /// Criar pedido
  Future<Either<Failure, OrderModel>> createOrder(OrderModel order);
  
  /// Atualizar status do pedido
  Future<Either<Failure, OrderModel>> updateOrderStatus(
    String orderId,
    OrderStatus newStatus,
  );
  
  /// Cancelar pedido
  Future<Either<Failure, void>> cancelOrder(String orderId);
}
