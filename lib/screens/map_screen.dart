import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../models/alert.dart';
import '../providers/alert_provider.dart';
import '../widgets/alert_details_sheet.dart';
import '../config/app_config.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    // Listen for position updates and center map when available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<AlertProvider>();
      if (provider.currentPosition != null) {
        _centerOnCurrentPosition(provider.currentPosition!);
      }
    });
  }

  void _centerOnCurrentPosition(Position position) {
    _mapController.move(
      LatLng(position.latitude, position.longitude),
      AppConfig.defaultZoom,
    );
  }

  void _centerOnDefaultLocation() {
    _mapController.move(
      const LatLng(AppConfig.defaultLatitude, AppConfig.defaultLongitude),
      AppConfig.defaultZoom,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Responder'),
        backgroundColor: Colors.red[700],
        foregroundColor: Colors.white,
        actions: [
          Consumer<AlertProvider>(
            builder: (context, provider, child) {
              return IconButton(
                icon: Icon(provider.isLoading ? Icons.sync : Icons.refresh),
                onPressed: provider.isLoading
                    ? null
                    : () {
                        // Manual refresh could be implemented here
                      },
              );
            },
          ),
        ],
      ),
      body: Consumer<AlertProvider>(
        builder: (context, provider, child) {
          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 64, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${provider.error}',
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      // Restart the provider
                      context.read<AlertProvider>();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: const LatLng(
                    AppConfig.defaultLatitude,
                    AppConfig.defaultLongitude,
                  ),
                  initialZoom: AppConfig.defaultZoom,
                  onTap: (_, __) => provider.clearSelectedAlert(),
                ),
                children: [
                  TileLayer(
                    urlTemplate: AppConfig.osmTileUrl,
                    userAgentPackageName: AppConfig.userAgent,
                  ),
                  MarkerLayer(markers: _buildMarkers(provider)),
                ],
              ),
              if (provider.selectedAlert != null)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: AlertDetailsSheet(
                    alert: provider.selectedAlert!,
                    onClose: () => provider.clearSelectedAlert(),
                  ),
                ),
              if (provider.isLoading)
                const Positioned(
                  top: 16,
                  right: 16,
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 8),
                          Text('Loading...'),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Consumer<AlertProvider>(
            builder: (context, provider, child) {
              if (provider.currentPosition != null) {
                return FloatingActionButton(
                  heroTag: "currentLocation",
                  mini: true,
                  onPressed: () =>
                      _centerOnCurrentPosition(provider.currentPosition!),
                  backgroundColor: Colors.blue,
                  child: const Icon(Icons.my_location, color: Colors.white),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: "defaultLocation",
            mini: true,
            onPressed: _centerOnDefaultLocation,
            backgroundColor: Colors.red[700],
            child: const Icon(Icons.home, color: Colors.white),
          ),
        ],
      ),
    );
  }

  List<Marker> _buildMarkers(AlertProvider provider) {
    final markers = <Marker>[];

    // Add current position marker
    if (provider.currentPosition != null) {
      markers.add(
        Marker(
          point: LatLng(
            provider.currentPosition!.latitude,
            provider.currentPosition!.longitude,
          ),
          width: 40,
          height: 40,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.blue,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(Icons.my_location, color: Colors.white, size: 20),
          ),
        ),
      );
    }

    // Add alert markers
    for (final alert in provider.alerts) {
      markers.add(
        Marker(
          point: LatLng(alert.latitude, alert.longitude),
          width: 50,
          height: 50,
          child: GestureDetector(
            onTap: () => provider.selectAlert(alert),
            child: Container(
              decoration: BoxDecoration(
                color: _getAlertColor(alert),
                shape: BoxShape.circle,
                border: Border.all(
                  color: provider.selectedAlert?.id == alert.id
                      ? Colors.white
                      : Colors.transparent,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(_getAlertIcon(alert), color: Colors.white, size: 24),
            ),
          ),
        ),
      );
    }

    return markers;
  }

  Color _getAlertColor(Alert alert) {
    switch (alert.status) {
      case 'validated':
        return Colors.orange;
      case 'dispatched':
        return Colors.red;
      case 'responding':
        return Colors.blue;
      case 'resolved':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getAlertIcon(Alert alert) {
    switch (alert.status) {
      case 'validated':
        return Icons.warning;
      case 'dispatched':
        return Icons.emergency;
      case 'responding':
        return Icons.directions_car;
      case 'resolved':
        return Icons.check_circle;
      default:
        return Icons.help;
    }
  }
}
