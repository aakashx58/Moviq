import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// Handles location permissions, reads the device's current location,
/// and performs reverse geocoding to get human-readable address.
class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();

  /// Determines the current position of the device.
  ///
  /// When location permission has not been granted yet, it requests
  /// permission from the user. Throws a descriptive [Exception] if the
  /// permission is denied or location services are disabled.
  Future<Position> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled. Please enable location services.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permission is denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permission is permanently denied. '
        'Please enable it in app settings.',
      );
    }

    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  /// Gets the current location with human-readable city name.
  Future<String> getCurrentLocationName() async {
    final position = await getCurrentLocation();
    return _getCityNameFromPosition(position);
  }

  /// Checks whether location permission has already been granted.
  Future<bool> hasPermission() async {
    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.whileInUse || permission == LocationPermission.always;
  }

  /// Performs reverse geocoding to get city name from position.
  Future<String> _getCityNameFromPosition(Position position) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        // Build city name from available components - try multiple fields
        final city = place.locality 
            ?? place.subAdministrativeArea 
            ?? place.administrativeArea 
            ?? place.subLocality 
            ?? place.thoroughfare 
            ?? '';
        final country = place.country ?? '';

        if (city.isNotEmpty && country.isNotEmpty) {
          return '$city, $country';
        } else if (city.isNotEmpty) {
          return city;
        } else if (country.isNotEmpty) {
          return country;
        }
      }
    } catch (_) {
      // Reverse geocoding failed
    }

    // Fallback to coordinates
    return '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
  }
}
