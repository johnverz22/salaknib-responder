# Emergency Responder App

A Flutter mobile application for emergency responders to receive, respond to, and manage accident alerts from a Laravel backend API.

## Features

- **Real-time Alert Monitoring**: Long-polling to fetch validated accident alerts
- **Interactive Map**: OpenStreetMap integration showing alert locations and responder position
- **Alert Management**: View alert details, respond to incidents, and track status changes
- **Navigation Integration**: Direct integration with Google Maps for turn-by-turn navigation
- **Final Reporting**: Submit incident resolution reports back to the backend

## Setup Instructions

### 1. Backend Configuration

Update the API base URL in `lib/services/api_service.dart`:

```dart
static const String baseUrl = 'https://your-laravel-api-domain.com/api';
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Generate JSON Serialization Code

```bash
flutter packages pub run build_runner build
```

### 4. Run the Application

```bash
flutter run
```

## API Integration

The app expects your Laravel backend to provide these endpoints:

### GET /api/respondent/alerts
**Parameters:**
- `lat`: Responder's latitude
- `lng`: Responder's longitude  
- `radius`: Search radius in kilometers

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "title": "Vehicle Accident",
      "description": "Multi-vehicle collision on highway",
      "latitude": 14.5995,
      "longitude": 120.9842,
      "status": "validated",
      "validated_by": {
        "id": 1,
        "name": "Dispatcher Name"
      },
      "responded_by": null,
      "alert_timestamp": "2024-01-15T10:30:00Z",
      "image_url": "https://your-domain.com/storage/alerts/image.jpg",
      "google_maps_url": "https://www.google.com/maps/search/?api=1&query=14.5995,120.9842"
    }
  ]
}
```

### POST /api/respondent/alerts/{alert}/respond
**Body for responding:**
```json
{
  "respondent_id": 123,
  "action": "respond"
}
```

**Body for resolving:**
```json
{
  "respondent_id": 123,
  "action": "resolve",
  "notes": "Incident resolved successfully. Medical assistance provided.",
  "response_metadata": {}
}
```

## App Workflow

1. **Map View**: Shows current location and nearby alerts as colored markers
2. **Alert Selection**: Tap markers to view alert details
3. **Respond**: Confirm response to change alert status to "responding"
4. **Navigate**: Open Google Maps for turn-by-turn navigation to incident
5. **Report**: Submit final incident report to mark as resolved

## Alert Status Flow

- **Validated** (Orange): Alert verified and ready for response
- **Dispatched** (Red): Alert assigned but no responder yet
- **Responding** (Blue): Responder en route to incident
- **Resolved** (Green): Incident handled and reported

## Permissions

The app requires:
- **Location**: To show responder position and calculate distances
- **Internet**: To communicate with backend API
- **External App Launch**: To open Google Maps for navigation

## Production Considerations

1. **Authentication**: Implement proper responder authentication
2. **Push Notifications**: Consider WebSocket or FCM for real-time alerts
3. **Offline Support**: Cache critical data for poor connectivity areas
4. **Error Handling**: Robust error handling for network failures
5. **Security**: Implement API authentication and HTTPS
6. **Performance**: Optimize polling frequency based on battery/data usage

## Architecture

- **State Management**: Provider pattern for reactive UI updates
- **API Layer**: HTTP client with proper error handling
- **Location Services**: Geolocator for GPS functionality
- **Map Integration**: Flutter Map with OpenStreetMap tiles
- **Navigation**: URL launcher for external Google Maps app

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
