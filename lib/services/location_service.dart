import 'package:geolocator/geolocator.dart';

class LocationResult {
  final double lat;
  final double lng;
  final String googleMapsUrl;

  const LocationResult({
    required this.lat,
    required this.lng,
    required this.googleMapsUrl,
  });
}

class LocationService {
  /// Builds a direct shareable Google Maps pin URL.
  static String buildMapsUrl(double lat, double lng) {
    return 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
  }

  /// Requests permission if needed and fetches the current GPS coordinates.
  Future<LocationResult> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('GPS_DISABLED');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('LOCATION_PERMISSION_DENIED');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('LOCATION_PERMISSION_FOREVER');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return LocationResult(
      lat: position.latitude,
      lng: position.longitude,
      googleMapsUrl: buildMapsUrl(position.latitude, position.longitude),
    );
  }
}
