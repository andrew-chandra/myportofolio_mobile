import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

/// Education entry synchronized with the Django REST Framework API
/// (`/api/v1/education/`, see `EducationSerializer`).
///
/// Django fields: id, title, description, kesan, thumbnail, started_at,
/// ended_at, star_count, is_starred, starred_by_names.
@JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
class Education {
  const Education({
    required this.title,
    required this.description,
    this.kesan,
    this.thumbnail,
    this.startedAt,
    this.endedAt,
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
    this.id,
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  // Field di bawah ini dibuat/dihitung oleh server, jadi tidak ikut dikirim
  // pada body POST.
  @JsonKey(includeToJson: false)
  final String? id;

  final String title;
  final String description;
  final String? kesan;
  final String? thumbnail;

  @JsonKey(includeToJson: false)
  final DateTime? startedAt;

  final DateTime? endedAt;

  @JsonKey(includeToJson: false)
  final int starCount;

  @JsonKey(includeToJson: false)
  final bool isStarred;

  @JsonKey(includeToJson: false)
  final String starredByNames;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
