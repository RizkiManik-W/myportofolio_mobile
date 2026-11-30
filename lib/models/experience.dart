import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// Work or organisation experience synchronized with the Django REST API.
///
/// Matches `ExperienceSerializer` in the Django backend. `fieldRename: snake`
/// maps Dart camelCase names (for example `startedAt`) to the API's
/// snake_case keys (`started_at`).
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    required this.title,
    required this.description,
    required this.startedAt,
    this.category = 'full-time',
    this.thumbnail = '',
    this.endedAt,
    this.id,
    this.starCount = 0,
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  /// The values Django accepts for `category`, with their display labels
  /// (same as `Experience.EXPERIENCE_CHOICES`).
  static const Map<String, String> categories = {
    'internship': 'Internship',
    'research': 'Research',
    'volunteer': 'Volunteer',
    'part-time': 'Part-Time',
    'full-time': 'Full-Time',
    'freelance': 'Freelance',
  };

  /// UUID assigned by Django, so it is never sent in a POST body.
  @JsonKey(includeToJson: false)
  final String? id;

  final String title;
  final String description;

  /// One of the keys of [categories], for example `internship`.
  @JsonKey(defaultValue: 'full-time')
  final String category;

  /// Optional image URL; Django returns `null` when there is none.
  @JsonKey(defaultValue: '')
  final String thumbnail;

  final DateTime startedAt;

  /// `null` means the experience is still going on.
  final DateTime? endedAt;

  /// Computed by Django, so it is read but never sent.
  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;

  bool get isOngoing => endedAt == null;

  /// Human-readable category, for example `Part-Time`.
  String get categoryLabel => categories[category] ?? category;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
