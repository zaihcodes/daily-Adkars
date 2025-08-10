import 'package:equatable/equatable.dart';

/// Domain entity representing a Zekr (remembrance).
class Zekr extends Equatable {
  final String id;
  final String description;
  final String reference;
  final String zekrText;
  final bool isCustom;

  const Zekr({
    required this.id,
    required this.description,
    required this.reference,
    required this.zekrText,
    this.isCustom = false,
  });

  @override
  List<Object?> get props => [id, description, reference, zekrText, isCustom];

  /// Returns a new instance with updated values.
  Zekr copyWith({
    String? id,
    String? description,
    String? reference,
    String? zekrText,
    bool? isCustom,
  }) {
    return Zekr(
      id: id ?? this.id,
      description: description ?? this.description,
      reference: reference ?? this.reference,
      zekrText: zekrText ?? this.zekrText,
      isCustom: isCustom ?? this.isCustom,
    );
  }
}