import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:speed_guarana/shared/models/user_model.dart';

part 'product_model.freezed.dart';
part 'product_model.g.dart';

enum ProductCategory {
  @JsonValue('tradicional')
  tradicional,
  @JsonValue('especial')
  especial,
  @JsonValue('premium')
  premium,
  @JsonValue('combo')
  combo,
  @JsonValue('acompanhamento')
  acompanhamento,
}

@freezed
class AddOn with _$AddOn {
  const factory AddOn({
    required String name,
    required double price,
    @Default(true) bool isAvailable,
  }) = _AddOn;

  factory AddOn.fromJson(Map<String, dynamic> json) => _$AddOnFromJson(json);
}

@freezed
class ProductModel with _$ProductModel {
  const factory ProductModel({
    required String id,
    required String companyId,
    required String name,
    required String description,
    required double price,
    required ProductCategory category,
    required String imageUrl,
    @Default(true) bool isAvailable,
    @Default(false) bool isFeatured,
    @Default(0) int sortOrder,
    @Default([]) List<AddOn> addOns,
    @Default([]) List<String> tags,
    @TimestampConverter() required DateTime createdAt,
    @TimestampConverter() DateTime? updatedAt,
  }) = _ProductModel;

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProductModel.fromJson({
      ...data,
      'id': doc.id,
    });
  }
}

extension ProductModelX on ProductModel {
  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id'); // Remove id pois é o document id
    return json;
  }
  
  String get categoryName {
    switch (category) {
      case ProductCategory.tradicional:
        return 'Tradicional';
      case ProductCategory.especial:
        return 'Especial';
      case ProductCategory.premium:
        return 'Premium';
      case ProductCategory.combo:
        return 'Combo';
      case ProductCategory.acompanhamento:
        return 'Acompanhamento';
    }
  }
}
