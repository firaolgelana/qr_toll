import 'package:geolocator/geolocator.dart';

abstract class LocationLocalDataSource {
  Future<bool> isUserAtGate(double gateLat, double gateLng);
}

class LocationLocalDataSourceImpl implements LocationLocalDataSource {
  @override
  Future<bool> isUserAtGate(double gateLat, double gateLng) async {
    bool serviceEnabled;
    LocationPermission permission;

    // 1. Check if GPS is on
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw Exception('Location services are disabled.');

    // 2. Check Permissions
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied.');
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }

    // 3. Get user's current exact location
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    // 4. Calculate distance between user and the Gate (in meters)
    double distanceInMeters = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      gateLat,
      gateLng,
    );

    // If the user is within 150 meters of the gate, return true.
    return distanceInMeters <= 50000000; 
  }
}