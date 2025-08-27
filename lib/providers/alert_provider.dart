import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../models/alert.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';

class AlertProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Alert> _alerts = [];
  Position? _currentPosition;
  bool _isLoading = false;
  String? _error;
  Alert? _selectedAlert;

  List<Alert> get alerts => _alerts;
  Position? get currentPosition => _currentPosition;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Alert? get selectedAlert => _selectedAlert;

  AlertProvider() {
    _initializeLocation();
    _startListening();
  }

  Future<void> _initializeLocation() async {
    _currentPosition = await LocationService.getCurrentPosition();
    notifyListeners();
  }

  void _startListening() {
    _isLoading = true;
    notifyListeners();

    _apiService.startPolling();
    _apiService.alertsStream.listen(
      (alerts) {
        _alerts = alerts;
        _error = null;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void selectAlert(Alert alert) {
    _selectedAlert = alert;
    notifyListeners();
  }

  void clearSelectedAlert() {
    _selectedAlert = null;
    notifyListeners();
  }

  Future<bool> respondToAlert(Alert alert) async {
    _isLoading = true;
    notifyListeners();

    try {
      // In a real app, you'd get the responder ID from authentication
      const int responderId = 1; // Placeholder
      final updatedAlert = await _apiService.respondToAlert(
        alert.id,
        responderId,
      );

      if (updatedAlert != null) {
        // Update local alert status with server response
        final index = _alerts.indexWhere((a) => a.id == alert.id);
        if (index != -1) {
          _alerts[index] = updatedAlert;
        }
      }

      _isLoading = false;
      notifyListeners();
      return updatedAlert != null;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> openNavigation(Alert alert) async {
    return await LocationService.openGoogleMaps(
      destinationLat: alert.latitude,
      destinationLng: alert.longitude,
      currentPosition: _currentPosition,
    );
  }

  Future<bool> submitFinalReport(Alert alert, String report) async {
    _isLoading = true;
    notifyListeners();

    try {
      // In a real app, you'd get the respondent ID from authentication
      const int respondentId = 1; // Placeholder
      final updatedAlert = await _apiService.submitFinalReport(
        alert.id,
        respondentId,
        report,
      );

      if (updatedAlert != null) {
        // Update local alert status with server response
        final index = _alerts.indexWhere((a) => a.id == alert.id);
        if (index != -1) {
          _alerts[index] = updatedAlert;
        }
        _selectedAlert = null;
      }

      _isLoading = false;
      notifyListeners();
      return updatedAlert != null;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  String getDistanceToAlert(Alert alert) {
    if (_currentPosition == null) return 'Unknown distance';

    final distance = LocationService.calculateDistance(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      alert.latitude,
      alert.longitude,
    );

    return LocationService.formatDistance(distance);
  }

  @override
  void dispose() {
    _apiService.stopPolling();
    super.dispose();
  }
}
