// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Alert _$AlertFromJson(Map<String, dynamic> json) => Alert(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String,
  description: json['description'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  status: json['status'] as String,
  validatedBy: json['validated_by'] == null
      ? null
      : ResponderInfo.fromJson(json['validated_by'] as Map<String, dynamic>),
  respondedBy: json['responded_by'] == null
      ? null
      : ResponderInfo.fromJson(json['responded_by'] as Map<String, dynamic>),
  respondedAt: json['responded_at'] as String?,
  responseNotes: json['response_notes'] as String?,
  alertTimestamp: json['alert_timestamp'] as String,
  imageUrl: json['image_url'] as String?,
  googleMapsUrl: json['google_maps_url'] as String,
);

Map<String, dynamic> _$AlertToJson(Alert instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'status': instance.status,
  'validated_by': instance.validatedBy,
  'responded_by': instance.respondedBy,
  'responded_at': instance.respondedAt,
  'response_notes': instance.responseNotes,
  'alert_timestamp': instance.alertTimestamp,
  'image_url': instance.imageUrl,
  'google_maps_url': instance.googleMapsUrl,
};

ResponderInfo _$ResponderInfoFromJson(Map<String, dynamic> json) =>
    ResponderInfo(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
    );

Map<String, dynamic> _$ResponderInfoToJson(ResponderInfo instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};
