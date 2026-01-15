import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speed_guarana/features/auth/presentation/providers/auth_provider.dart';
import 'package:speed_guarana/features/cart/presentation/providers/cart_provider.dart';
import 'package:speed_guarana/features/orders/data/models/order_model.dart';
import 'package:speed_guarana/features/orders/domain/repositories/orders_repository.dart';

// Provider de pedidos por status específico
final ordersByStatusProvider =
    StreamProvider.family<List<OrderModel>, OrderStatus?>((ref, status) {
  final user = ref.watch(authStateProvider).asData?.value;

  if (user == null) {
    return Stream.value([]);
  }

  final repository = ref.watch(ordersRepositoryProvider);
  return repository.watchOrders(
    companyId: user.companyId,
    status: status,
  );
});

// Provider de pedidos pendentes
final pendingOrdersProvider = ordersByStatusProvider(OrderStatus.pending);

// Provider de pedidos em preparo
final preparingOrdersProvider = ordersByStatusProvider(OrderStatus.preparing);

// Provider de pedidos prontos
final readyOrdersProvider = ordersByStatusProvider(OrderStatus.ready);

// Provider de pedidos concluídos
final completedOrdersProvider = ordersByStatusProvider(OrderStatus.completed);

// Provider para um pedido específico
final orderByIdProvider =
    FutureProvider.family<OrderModel?, String>((ref, orderId) async {
  final repository = ref.watch(ordersRepositoryProvider);
  final result = await repository.getOrderById(orderId);

  return result.fold(
    (failure) => null,
    (order) => order,
  );
});

// Provider de contador de pedidos pendentes
final pendingOrdersCountProvider = Provider<int>((ref) {
  final pendingOrders = ref.watch(pendingOrdersProvider);
  return pendingOrders.when(
    data: (orders) => orders.length,
    loading: () => 0,
    error: (error, stack) => 0,
  );
});

// Controller para ações de pedidos (moderador)
final ordersModeratorControllerProvider =
    Provider<OrdersModeratorController>((ref) {
  return OrdersModeratorController(ref);
});

class OrdersModeratorController {
  final Ref _ref;

  OrdersModeratorController(this._ref);

  OrdersRepository get _repository => _ref.read(ordersRepositoryProvider);

  Future<bool> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    final result = await _repository.updateOrderStatus(orderId, newStatus);
    return result.isRight();
  }

  Future<bool> cancelOrder(String orderId) async {
    final result = await _repository.cancelOrder(orderId);
    return result.isRight();
  }

  /// Avança o pedido para o próximo status
  Future<bool> advanceOrderStatus(OrderModel order) async {
    OrderStatus nextStatus;

    switch (order.status) {
      case OrderStatus.pending:
        nextStatus = OrderStatus.preparing;
      case OrderStatus.preparing:
        nextStatus = OrderStatus.ready;
      case OrderStatus.ready:
        nextStatus = OrderStatus.completed;
      case OrderStatus.completed:
      case OrderStatus.cancelled:
        return false; // Não pode avançar mais
    }

    return await updateOrderStatus(order.id, nextStatus);
  }

  /// Retorna o nome da ação para avançar o status
  String getAdvanceActionLabel(OrderStatus currentStatus) {
    switch (currentStatus) {
      case OrderStatus.pending:
        return 'Iniciar Preparo';
      case OrderStatus.preparing:
        return 'Marcar como Pronto';
      case OrderStatus.ready:
        return 'Marcar como Concluído';
      case OrderStatus.completed:
      case OrderStatus.cancelled:
        return '';
    }
  }
}
