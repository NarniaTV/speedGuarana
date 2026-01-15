import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:speed_guarana/shared/models/user_model.dart';

part 'order_model.freezed.dart';
part 'order_model.g.dart';

enum OrderStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('preparing')
  preparing,
  @JsonValue('ready')
  ready,
  @JsonValue('completed')
  completed,
  @JsonValue('cancelled')
  cancelled,
}

enum PaymentMethod {
  @JsonValue('pix')
  pix,
  @JsonValue('cash')
  cash,
  @JsonValue('credit_card')
  creditCard,
  @JsonValue('debit_card')
  debitCard,
}

@freezed
class OrderItem with _$OrderItem {
  const factory OrderItem({
    required String productId,
    required String productName,
    required double productPrice,
    required String productImage,
    required int quantity,
    @Default([]) List<String> selectedAddOns,
    @Default(0.0) double addOnsPrice,
    @Default('') String observations,
  }) = _OrderItem;

  factory OrderItem.fromJson(Map<String, dynamic> json) =>
      _$OrderItemFromJson(json);
}

@freezed
class OrderModel with _$OrderModel {
  const factory OrderModel({
    required String id,
    required String companyId,
    required String userId,
    required String userName,
    required OrderStatus status,
    required List<OrderItem> items,
    required double subtotal,
    required double deliveryFee,
    required double total,
    required PaymentMethod paymentMethod,
    @Default('') String tableNumber,
    @Default('') String observations,
    @TimestampConverter() required DateTime createdAt,
    @TimestampConverter() DateTime? updatedAt,
    @TimestampConverter() DateTime? completedAt,
  }) = _OrderModel;

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OrderModel.fromJson({
      ...data,
      'id': doc.id,
    });
  }
}

extension OrderModelX on OrderModel {
  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }

  String get statusName {
    switch (status) {
      case OrderStatus.pending:
        return 'Pendente';
      case OrderStatus.preparing:
        return 'Em Preparo';
      case OrderStatus.ready:
        return 'Pronto';
      case OrderStatus.completed:
        return 'Concluído';
      case OrderStatus.cancelled:
        return 'Cancelado';
    }
  }

  String get paymentMethodName {
    switch (paymentMethod) {
      case PaymentMethod.pix:
        return 'PIX';
      case PaymentMethod.cash:
        return 'Dinheiro';
      case PaymentMethod.creditCard:
        return 'Cartão de Crédito';
      case PaymentMethod.debitCard:
        return 'Cartão de Débito';
    }
  }
}

extension OrderItemX on OrderItem {
  double get total => (productPrice + addOnsPrice) * quantity;
}
