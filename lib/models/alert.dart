import 'package:json_annotation/json_annotation.dart';

part 'alert.g.dart';

@JsonSerializable()
class Alert {
  final int id;
  final String title;
  final String description;
  final double latitude;
  final double longitude;
  final String status;
  @JsonKey(name: 'validated_by')
  final ResponderInfo? validatedBy;
  @JsonKey(name: 'responded_by')
  final ResponderInfo? respondedBy;
  @JsonKey(name: 'responded_at')
  final String? respondedAt;
  @JsonKey(name: 'response_notes')
  final String? responseNotes;
  @JsonKey(name: 'alert_timestamp')
  final String alertTimestamp;
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  @JsonKey(name: 'google_maps_url')
  final String googleMapsUrl;

  Alert({
    required this.id,
    required this.title,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.status,
    this.validatedBy,
    this.respondedBy,
    this.respondedAt,
    this.responseNotes,
    required this.alertTimestamp,
    this.imageUrl,
    required this.googleMapsUrl,
  });

  factory Alert.fromJson(Map<String, dynamic> json) => _$AlertFromJson(json);
  Map<String, dynamic> toJson() => _$AlertToJson(this);

  bool get isValidated => status == 'validated';
  bool get isDispatched => status == 'dispatched';
  bool get isResponding => status == 'responding';
  bool get isResolved => status == 'resolved';
}

@JsonSerializable()
class ResponderInfo {
  final int id;
  final String name;

  ResponderInfo({required this.id, required this.name});

  factory ResponderInfo.fromJson(Map<String, dynamic> json) =>
      _$ResponderInfoFromJson(json);
  Map<String, dynamic> toJson() => _$ResponderInfoToJson(this);
}
