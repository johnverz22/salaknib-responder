import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../models/alert.dart';
import '../models/api_response.dart';
import '../config/app_config.dart';

class ApiService {
  static const String baseUrl = AppConfig.baseUrl;
  static const Duration pollInterval = AppConfig.pollInterval;

  Timer? _pollTimer;
  StreamController<List<Alert>>? _alertsController;

  Stream<List<Alert>> get alertsStream => _alertsController!.stream;

  void startPolling() {
    _alertsController = StreamController<List<Alert>>.broadcast();
    _pollTimer = Timer.periodic(pollInterval, (_) => _fetchAlerts());
    _fetchAlerts(); // Initial fetch
  }

  void stopPolling() {
    _pollTimer?.cancel();
    _alertsController?.close();
  }

  Future<void> _fetchAlerts() async {
    try {
      debugPrint('Fetching alerts...');
      final position = await _getCurrentPosition();
      debugPrint('Got position: ${position.latitude}, ${position.longitude}');
      final alerts = await getValidatedAlerts(
        lat: position.latitude,
        lng: position.longitude,
        radius: AppConfig.defaultSearchRadius,
      );
      debugPrint('Fetched ${alerts.length} alerts');
      _alertsController?.add(alerts);
    } catch (e) {
      debugPrint('Error fetching alerts: $e');
      _alertsController?.addError(e);
    }
  }

  Future<List<Alert>> getValidatedAlerts({
    required double lat,
    required double lng,
    required double radius,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl${AppConfig.alertsEndpoint}').replace(
        queryParameters: {
          'lat': lat.toString(),
          'lng': lng.toString(),
          'radius': radius.toString(),
        },
      );

      debugPrint('Making API request to: $uri');

      final response = await http
          .get(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      debugPrint('API Response status: ${response.statusCode}');
      debugPrint('API Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);

        // Handle direct array response
        if (responseBody is List) {
          return responseBody
              .map((alertJson) => Alert.fromJson(alertJson))
              .toList();
        }

        // Handle wrapped response (if API changes later)
        if (responseBody is Map<String, dynamic>) {
          final alertsResponse = AlertsResponse.fromJson(responseBody);
          return alertsResponse.data;
        }

        throw Exception('Unexpected response format');
      } else {
        throw Exception(
          'Failed to load alerts: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('Network error details: $e');
      throw Exception('Network error: $e');
    }
  }

  Future<Alert?> respondToAlert(int alertId, int respondentId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl${AppConfig.respondToAlertEndpoint(alertId)}'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({'respondent_id': respondentId, 'action': 'respond'}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['success'] == true && responseData['alert'] != null) {
          return Alert.fromJson(responseData['alert']);
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error responding to alert: $e');
      return null;
    }
  }

  Future<Alert?> submitFinalReport(
    int alertId,
    int respondentId,
    String report,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl${AppConfig.respondToAlertEndpoint(alertId)}'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'respondent_id': respondentId,
          'action': 'resolve',
          'notes': report,
          'response_metadata': {},
        }),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['success'] == true && responseData['alert'] != null) {
          return Alert.fromJson(responseData['alert']);
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error submitting final report: $e');
      return null;
    }
  }

  Future<Position> _getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }

    return await Geolocator.getCurrentPosition();
  }
}
