import 'package:geolocator/geolocator.dart';

import '../../core/utils/logger.dart';

/// Thin wrapper around geolocator — returns `null` on any permission or
/// availability issue instead of throwing, because we never want location
/// to block an emergency alert from being raised.
class LocationService {
  Future<Position?> currentPosition() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return null;

      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever ||
          perm == LocationPermission.denied) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 8),
      );
    } catch (e, st) {
      log.w('Location lookup failed', error: e, stackTrace: st);
      return null;
    }
  }
}
