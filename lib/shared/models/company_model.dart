import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:speed_guarana/shared/models/user_model.dart';

part 'company_model.freezed.dart';
part 'company_model.g.dart';

@freezed
class CompanyTheme with _$CompanyTheme {
  const factory CompanyTheme({
    required String primaryColor,
    @Default('') String logoUrl,
  }) = _CompanyTheme;

  factory CompanyTheme.fromJson(Map<String, dynamic> json) =>
      _$CompanyThemeFromJson(json);
}

@freezed
class CompanySettings with _$CompanySettings {
  const factory CompanySettings({
    @Default(0.0) double deliveryFee,
    @Default('') String wifiPassword,
    @Default(true) bool acceptsDelivery,
    @Default(true) bool acceptsPickup,
    @Default('') String phone,
    @Default('') String address,
  }) = _CompanySettings;

  factory CompanySettings.fromJson(Map<String, dynamic> json) =>
      _$CompanySettingsFromJson(json);
}

@freezed
class CompanyModel with _$CompanyModel {
  const factory CompanyModel({
    required String id,
    required String name,
    required String ownerId,
    required CompanyTheme theme,
    required CompanySettings settings,
    @Default(true) bool isActive,
    @TimestampConverter() required DateTime createdAt,
    @TimestampConverter() DateTime? updatedAt,
  }) = _CompanyModel;

  factory CompanyModel.fromJson(Map<String, dynamic> json) =>
      _$CompanyModelFromJson(json);

  factory CompanyModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CompanyModel.fromJson({
      ...data,
      'id': doc.id,
    });
  }
}

extension CompanyModelX on CompanyModel {
  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }
}
