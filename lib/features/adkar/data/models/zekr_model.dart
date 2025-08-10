import '../../domain/entities/zekr.dart';

/// Model representing a Zekr that can be persisted or loaded from JSON.
class ZekrModel extends Zekr {
  ZekrModel({
    required String id,
    required String description,
    required String reference,
    required String zekrText,
    bool isCustom = false,
  }) : super(
          id: id,
          description: description,
          reference: reference,
          zekrText: zekrText,
          isCustom: isCustom,
        );

  /// Creates a [ZekrModel] from a JSON map.
  factory ZekrModel.fromJson(Map<String, dynamic> json) {
    return ZekrModel(
      id: json['id'] as String,
      description: json['description'] as String,
      reference: json['reference'] as String,
      zekrText: json['zekr'] as String,
      isCustom: json['isCustom'] as bool? ?? false,
    );
  }

  /// Converts this object to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'reference': reference,
      'zekr': zekrText,
      'isCustom': isCustom,
    };
  }
}