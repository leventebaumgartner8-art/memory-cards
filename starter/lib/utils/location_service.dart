import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

Future<String?> detectPlaceName() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return null;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 15),
      ),
    );

    final geocoding = Geocoding();
    final places = await geocoding.placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );
    if (places.isEmpty) return null;

    final place = places.first;
    final String locality = place.locality ?? '';
    final String area = place.subAdministrativeArea ?? '';
    final String country = place.country ?? '';
    final String city = locality.isNotEmpty ? locality : area;

    final parts = <String>[city, country]
        .where((part) => part.isNotEmpty)
        .toList();
    return parts.isEmpty ? null : parts.join(', ');
  } catch (_) {
    return null;
  }
}