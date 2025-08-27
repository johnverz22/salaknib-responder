class AppConfig {
  // API Configuration
  static const String baseUrl =
      'http://10.0.2.2:8000'; // Android emulator localhost IP
  static const Duration pollInterval = Duration(seconds: 10);
  static const double defaultSearchRadius = 50.0; // kilometers

  // API Endpoints
  static const String alertsEndpoint = '/api/respondent/alerts';
  static String respondToAlertEndpoint(int alertId) =>
      '/api/respondent/alerts/$alertId/respond';

  // Map Configuration
  static const double defaultLatitude = 16.6159; // La Union, Philippines
  static const double defaultLongitude = 120.3209;
  static const double defaultZoom = 13.0;

  // OpenStreetMap Tile Server
  static const String osmTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String userAgent = 'com.example.salaknib_responder';

  // App Settings
  static const int minReportLength = 10;
  static const Duration locationUpdateInterval = Duration(seconds: 30);

  // Quick Report Options
  static const List<String> quickReportOptions = [
    'Incident resolved successfully',
    'Medical assistance provided',
    'Referred to hospital',
    'False alarm',
    'Duplicate report',
    'Unable to locate incident',
    'Incident already handled by others',
  ];
}
