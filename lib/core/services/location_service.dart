import 'dart:math';
import 'package:geolocator/geolocator.dart';

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  Position? _currentPosition;
  bool _locationInitialized = false;

  /// Get current location with permission handling
  Future<Position?> getCurrentLocation() async {
    try {
      print('Starting location acquisition...');

      // Check and request permission
      final permissionStatus = await _handleLocationPermission();
      if (!permissionStatus) {
        print('Location permissions are denied - cannot get location');
        return null;
      }

      print('Permissions granted, getting current position...');

      // Get current position with timeout
      _currentPosition =
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 10,
            ),
          ).timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw Exception('Location request timed out');
            },
          );

      print(
        'Location obtained: ${_currentPosition?.latitude}, ${_currentPosition?.longitude}',
      );
      _locationInitialized = true;
      return _currentPosition;
    } catch (e) {
      print('Error getting location: $e');
      _locationInitialized = false;
      return null;
    }
  }

  /// Handle location permission requests
  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    print('Location services enabled: $serviceEnabled');

    if (!serviceEnabled) {
      print('Location services are disabled - opening settings');
      // Try to open location settings
      await Geolocator.openLocationSettings();
      return false;
    }

    // Check current permission status
    permission = await Geolocator.checkPermission();
    print('Current permission status: $permission');

    if (permission == LocationPermission.denied) {
      print('Requesting location permission...');
      permission = await Geolocator.requestPermission();
      print('Permission after request: $permission');

      if (permission == LocationPermission.denied) {
        print('Location permissions are denied after request');
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      print('Location permissions are permanently denied');
      // On iOS, user needs to go to Settings manually
      return false;
    }

    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      print('Location permission granted: $permission');
      return true;
    }

    print('Unexpected permission status: $permission');
    return false;
  }

  /// Calculate distance between two coordinates using Haversine formula
  double calculateDistance(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    const double earthRadius = 6371; // Earth radius in kilometers

    double dLat = _degreesToRadians(endLatitude - startLatitude);
    double dLng = _degreesToRadians(endLongitude - startLongitude);

    double a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(startLatitude)) *
            cos(_degreesToRadians(endLatitude)) *
            sin(dLng / 2) *
            sin(dLng / 2);

    double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c; // Distance in kilometers
  }

  /// Convert degrees to radians
  double _degreesToRadians(double degrees) {
    return degrees * (pi / 180);
  }

  /// Calculate distance from current location to given coordinates
  Future<String> getDistanceFromCurrentLocation(
    double destinationLat,
    double destinationLng,
  ) async {
    try {
      // Get current location if not already obtained
      if (!_locationInitialized || _currentPosition == null) {
        final position = await getCurrentLocation();
        if (position == null) {
          return 'Location permission denied';
        }
      }

      if (_currentPosition == null) {
        return 'Location unavailable';
      }

      double distance = calculateDistance(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        destinationLat,
        destinationLng,
      );

      // Format distance appropriately
      if (distance < 0.1) {
        return '${(distance * 1000).toInt()} m away';
      } else if (distance < 1) {
        return '${(distance * 1000).toInt()} m away';
      } else if (distance < 10) {
        return '${distance.toStringAsFixed(1)} km away';
      } else {
        return '${distance.toStringAsFixed(0)} km away';
      }
    } catch (e) {
      print('Error calculating distance: $e');
      // Provide more specific error messages
      if (e.toString().contains('permission')) {
        return 'Location permission denied';
      } else if (e.toString().contains('disabled')) {
        return 'Location services disabled';
      } else {
        return 'Distance unavailable';
      }
    }
  }

  /// Get formatted address from coordinates (optional - requires geocoding)
  String getFormattedLocation(double lat, double lng) {
    return 'Lat: ${lat.toStringAsFixed(4)}, Lng: ${lng.toStringAsFixed(4)}';
  }

  /// Check if location services are available
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Get current position without permission checks (for cached position)
  Position? get currentPosition => _currentPosition;

  /// Check if location is initialized
  bool get isLocationInitialized => _locationInitialized;

  /// Refresh location
  Future<Position?> refreshLocation() async {
    _locationInitialized = false;
    _currentPosition = null;
    return await getCurrentLocation();
  }

  /// Request location permission explicitly (useful for UI buttons)
  Future<LocationPermission> requestLocationPermission() async {
    try {
      // Check if location services are enabled first
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        return LocationPermission.denied;
      }

      // Check current permission
      LocationPermission permission = await Geolocator.checkPermission();

      // If denied, request permission
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      return permission;
    } catch (e) {
      print('Error requesting location permission: $e');
      return LocationPermission.denied;
    }
  }

  /// Get permission status string for UI display
  Future<String> getLocationPermissionStatus() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      print('DEBUG: Location services enabled: $serviceEnabled');

      if (!serviceEnabled) {
        return 'Location services disabled';
      }

      final permission = await Geolocator.checkPermission();
      print('DEBUG: Current permission: $permission');

      switch (permission) {
        case LocationPermission.always:
          return 'Location access granted (always)';
        case LocationPermission.whileInUse:
          return 'Location access granted (while in use)';
        case LocationPermission.denied:
          return 'Location permission denied - tap "Refresh Location" to grant';
        case LocationPermission.deniedForever:
          return 'Location permission permanently denied - enable in Settings';
        case LocationPermission.unableToDetermine:
          return 'Unable to determine location permission';
      }
    } catch (e) {
      print('DEBUG: Error checking permission: $e');
      return 'Error checking location permission: $e';
    }
  }

  /// Test method to force permission request (useful for debugging)
  Future<void> testLocationPermissionRequest() async {
    try {
      print('DEBUG: Testing location permission request...');

      // Check services
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      print('DEBUG: Services enabled: $serviceEnabled');

      if (!serviceEnabled) {
        print('DEBUG: Opening location settings...');
        await Geolocator.openLocationSettings();
        return;
      }

      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();
      print('DEBUG: Initial permission: $permission');

      // Request permission
      if (permission == LocationPermission.denied) {
        print('DEBUG: Requesting permission...');
        permission = await Geolocator.requestPermission();
        print('DEBUG: Permission after request: $permission');
      }

      // Try to get location
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        print('DEBUG: Permission granted, trying to get location...');
        final position = await Geolocator.getCurrentPosition();
        print(
          'DEBUG: Got position: ${position.latitude}, ${position.longitude}',
        );
      }
    } catch (e) {
      print('DEBUG: Error in test: $e');
    }
  }
}
