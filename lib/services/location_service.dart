import 'package:geolocator/geolocator.dart';
import '../models/haadi_path.dart';
import 'dart:math';

class LocationService {
  static LocationService? _instance;
  LocationService._();
  static LocationService get instance => _instance ??= LocationService._();

  Future<bool> requestPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return false;
    }
    if (permission == LocationPermission.deniedForever) return false;
    return true;
  }

  Future<Position?> getCurrentPosition() async {
    try {
      final hasPermission = await requestPermission();
      if (!hasPermission) return null;
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      return null;
    }
  }

  Stream<Position> positionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    );
  }

  /// Check if user is within [thresholdMeters] of any point on the path
  bool isNearPath(Position userPos, HaadiPath path,
      {double thresholdMeters = 100}) {
    for (final point in path.points) {
      final distance = Geolocator.distanceBetween(
        userPos.latitude,
        userPos.longitude,
        point.lat,
        point.lng,
      );
      if (distance <= thresholdMeters) return true;
    }
    return false;
  }

  double distanceBetween(
      double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }
}
