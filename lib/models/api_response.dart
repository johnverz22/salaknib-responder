import 'package:json_annotation/json_annotation.dart';
import 'alert.dart';

part 'api_response.g.dart';

@JsonSerializable()
class AlertsResponse {
  final bool success;
  final List<Alert> data;
  final String? message;

  AlertsResponse({required this.success, required this.data, this.message});

  factory AlertsResponse.fromJson(Map<String, dynamic> json) =>
      _$AlertsResponseFromJson(json);
  Map<String, dynamic> toJson() => _$AlertsResponseToJson(this);
}

@JsonSerializable()
class ApiResponse {
  final bool success;
  final String message;
  final dynamic data;

  ApiResponse({required this.success, required this.message, this.data});

  factory ApiResponse.fromJson(Map<String, dynamic> json) =>
      _$ApiResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ApiResponseToJson(this);
}
