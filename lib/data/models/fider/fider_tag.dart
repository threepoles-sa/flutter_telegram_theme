import 'package:freezed_annotation/freezed_annotation.dart';

part '../freezed/fider/fider_tag.freezed.dart';
part 'fider_tag.g.dart';

/// Fider Tag model
/// Documentation: https://docs.fider.io/api/tags
@freezed
abstract class FiderTag with _$FiderTag {
  const factory FiderTag({
    required int id,
    required String name,
    required String slug,
    required String color,
    required bool isPublic,
  }) = _FiderTag;

  factory FiderTag.fromJson(Map<String, dynamic> json) =>
      _$FiderTagFromJson(json);
}
