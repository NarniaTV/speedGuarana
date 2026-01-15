import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:speed_guarana/features/orders/data/models/order_model.dart';

class AnalyticsRepository {
  final FirebaseFirestore _firestore;

  AnalyticsRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Calcula total de vendas dos pedidos concluídos
  Future<double> getTotalSales(String companyId) async {
    final snapshot = await _firestore
        .collection('orders')
        .where('companyId', isEqualTo: companyId)
        .where('status', isEqualTo: 'completed')
        .get();

    return snapshot.docs.fold<double>(
      0.0,
      (total, doc) => total + (doc.data()['total'] as num).toDouble(),
    );
  }

  /// Calcula vendas de hoje
  Future<double> getTodaySales(String companyId) async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);

    final snapshot = await _firestore
        .collection('orders')
        .where('companyId', isEqualTo: companyId)
        .where('status', isEqualTo: 'completed')
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .get();

    return snapshot.docs.fold<double>(
      0.0,
      (total, doc) => total + (doc.data()['total'] as num).toDouble(),
    );
  }

  /// Conta total de pedidos por status
  Future<Map<OrderStatus, int>> getOrdersCountByStatus(String companyId) async {
    final snapshot = await _firestore
        .collection('orders')
        .where('companyId', isEqualTo: companyId)
        .get();

    final counts = <OrderStatus, int>{
      OrderStatus.pending: 0,
      OrderStatus.preparing: 0,
      OrderStatus.ready: 0,
      OrderStatus.completed: 0,
      OrderStatus.cancelled: 0,
    };

    for (final doc in snapshot.docs) {
      final statusString = doc.data()['status'] as String;
      final status = _parseOrderStatus(statusString);
      if (status != null) {
        counts[status] = (counts[status] ?? 0) + 1;
      }
    }

    return counts;
  }

  /// Obtém top produtos mais vendidos
  Future<List<TopProduct>> getTopProducts(String companyId, {int limit = 5}) async {
    final snapshot = await _firestore
        .collection('orders')
        .where('companyId', isEqualTo: companyId)
        .where('status', isEqualTo: 'completed')
        .get();

    // Agregar produtos
    final productSales = <String, TopProduct>{};

    for (final doc in snapshot.docs) {
      final items = doc.data()['items'] as List<dynamic>;
      for (final item in items) {
        final productId = item['productId'] as String;
        final productName = item['productName'] as String;
        final quantity = item['quantity'] as int;
        final total = (item['productPrice'] as num).toDouble() * quantity;

        if (productSales.containsKey(productId)) {
          final existing = productSales[productId]!;
          productSales[productId] = TopProduct(
            productId: productId,
            productName: productName,
            quantitySold: existing.quantitySold + quantity,
            totalRevenue: existing.totalRevenue + total,
          );
        } else {
          productSales[productId] = TopProduct(
            productId: productId,
            productName: productName,
            quantitySold: quantity,
            totalRevenue: total,
          );
        }
      }
    }

    // Ordenar por quantidade vendida
    final sorted = productSales.values.toList()
      ..sort((a, b) => b.quantitySold.compareTo(a.quantitySold));

    return sorted.take(limit).toList();
  }

  /// Calcula ticket médio
  Future<double> getAverageTicket(String companyId) async {
    final snapshot = await _firestore
        .collection('orders')
        .where('companyId', isEqualTo: companyId)
        .where('status', isEqualTo: 'completed')
        .get();

    if (snapshot.docs.isEmpty) return 0.0;

    final total = snapshot.docs.fold<double>(
      0.0,
      (acc, doc) => acc + (doc.data()['total'] as num).toDouble(),
    );

    return total / snapshot.docs.length;
  }

  OrderStatus? _parseOrderStatus(String status) {
    switch (status) {
      case 'pending':
        return OrderStatus.pending;
      case 'preparing':
        return OrderStatus.preparing;
      case 'ready':
        return OrderStatus.ready;
      case 'completed':
        return OrderStatus.completed;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return null;
    }
  }
}

class TopProduct {
  final String productId;
  final String productName;
  final int quantitySold;
  final double totalRevenue;

  TopProduct({
    required this.productId,
    required this.productName,
    required this.quantitySold,
    required this.totalRevenue,
  });
}
