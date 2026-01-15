import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speed_guarana/features/auth/presentation/providers/auth_provider.dart';
import 'package:speed_guarana/features/orders/data/models/order_model.dart';
import 'package:speed_guarana/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:speed_guarana/features/orders/domain/repositories/orders_repository.dart';
import 'package:speed_guarana/features/products/data/models/product_model.dart';

// Provider do repository de pedidos
final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  return OrdersRepositoryImpl();
});

// Model para item do carrinho (local)
class CartItem {
  final ProductModel product;
  final int quantity;
  final List<AddOn> selectedAddOns;
  final String observations;

  CartItem({
    required this.product,
    required this.quantity,
    required this.selectedAddOns,
    required this.observations,
  });

  CartItem copyWith({
    ProductModel? product,
    int? quantity,
    List<AddOn>? selectedAddOns,
    String? observations,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      selectedAddOns: selectedAddOns ?? this.selectedAddOns,
      observations: observations ?? this.observations,
    );
  }

  double get productTotal => product.price * quantity;

  double get addOnsTotal {
    final addOnsPrice = selectedAddOns.fold<double>(
      0.0,
      (sum, addOn) => sum + addOn.price,
    );
    return addOnsPrice * quantity;
  }

  double get total => productTotal + addOnsTotal;

  OrderItem toOrderItem() {
    return OrderItem(
      productId: product.id,
      productName: product.name,
      productPrice: product.price,
      productImage: product.imageUrl,
      quantity: quantity,
      selectedAddOns: selectedAddOns.map((a) => a.name).toList(),
      addOnsPrice: selectedAddOns.fold<double>(
        0.0,
        (sum, addOn) => sum + addOn.price,
      ),
      observations: observations,
    );
  }
}

// State do carrinho
class CartState {
  final List<CartItem> items;
  final double deliveryFee;

  CartState({
    required this.items,
    this.deliveryFee = 5.0, // TODO: Pegar da empresa
  });

  CartState copyWith({
    List<CartItem>? items,
    double? deliveryFee,
  }) {
    return CartState(
      items: items ?? this.items,
      deliveryFee: deliveryFee ?? this.deliveryFee,
    );
  }

  double get subtotal =>
      items.fold<double>(0.0, (sum, item) => sum + item.total);

  double get total => subtotal + deliveryFee;

  int get itemCount => items.fold<int>(0, (sum, item) => sum + item.quantity);

  bool get isEmpty => items.isEmpty;
}

// Notifier do carrinho
class CartNotifier extends StateNotifier<CartState> {
  CartNotifier() : super(CartState(items: []));

  void addItem({
    required ProductModel product,
    required int quantity,
    required List<AddOn> selectedAddOns,
    String observations = '',
  }) {
    // Verifica se o produto já está no carrinho com os mesmos adicionais
    final existingIndex = state.items.indexWhere(
      (item) =>
          item.product.id == product.id &&
          _areSameAddOns(item.selectedAddOns, selectedAddOns) &&
          item.observations == observations,
    );

    if (existingIndex >= 0) {
      // Atualiza quantidade do item existente
      final updatedItems = List<CartItem>.from(state.items);
      updatedItems[existingIndex] = updatedItems[existingIndex].copyWith(
        quantity: updatedItems[existingIndex].quantity + quantity,
      );
      state = state.copyWith(items: updatedItems);
    } else {
      // Adiciona novo item
      final newItem = CartItem(
        product: product,
        quantity: quantity,
        selectedAddOns: selectedAddOns,
        observations: observations,
      );
      state = state.copyWith(items: [...state.items, newItem]);
    }
  }

  bool _areSameAddOns(List<AddOn> addOns1, List<AddOn> addOns2) {
    if (addOns1.length != addOns2.length) return false;

    final names1 = addOns1.map((a) => a.name).toSet();
    final names2 = addOns2.map((a) => a.name).toSet();

    return names1.containsAll(names2) && names2.containsAll(names1);
  }

  void removeItem(int index) {
    final updatedItems = List<CartItem>.from(state.items);
    updatedItems.removeAt(index);
    state = state.copyWith(items: updatedItems);
  }

  void updateQuantity(int index, int newQuantity) {
    if (newQuantity <= 0) {
      removeItem(index);
      return;
    }

    final updatedItems = List<CartItem>.from(state.items);
    updatedItems[index] = updatedItems[index].copyWith(quantity: newQuantity);
    state = state.copyWith(items: updatedItems);
  }

  void incrementQuantity(int index) {
    updateQuantity(index, state.items[index].quantity + 1);
  }

  void decrementQuantity(int index) {
    updateQuantity(index, state.items[index].quantity - 1);
  }

  void clear() {
    state = CartState(items: []);
  }
}

// Provider do carrinho
final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier();
});

// Provider do controller de pedidos
final ordersControllerProvider = Provider<OrdersController>((ref) {
  return OrdersController(ref);
});

class OrdersController {
  final Ref _ref;

  OrdersController(this._ref);

  OrdersRepository get _repository => _ref.read(ordersRepositoryProvider);

  Future<bool> createOrderFromCart({
    required PaymentMethod paymentMethod,
    String tableNumber = '',
    String observations = '',
  }) async {
    final user = _ref.read(authStateProvider).asData?.value;
    if (user == null) return false;

    final cartState = _ref.read(cartProvider);
    if (cartState.isEmpty) return false;

    final order = OrderModel(
      id: '', // Será gerado pelo Firestore
      companyId: user.companyId,
      userId: user.id,
      userName: user.name,
      status: OrderStatus.pending,
      items: cartState.items.map((item) => item.toOrderItem()).toList(),
      subtotal: cartState.subtotal,
      deliveryFee: cartState.deliveryFee,
      total: cartState.total,
      paymentMethod: paymentMethod,
      tableNumber: tableNumber,
      observations: observations,
      createdAt: DateTime.now(),
    );

    final result = await _repository.createOrder(order);

    return result.fold(
      (failure) => false,
      (createdOrder) {
        // Limpa o carrinho após criar o pedido
        _ref.read(cartProvider.notifier).clear();
        return true;
      },
    );
  }
}
