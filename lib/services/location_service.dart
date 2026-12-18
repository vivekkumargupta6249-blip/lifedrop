import 'package:geolocator/geolocator.dart';
class LocationService {
  static Future<Position?> getCurrentLocation() async {
    try {
      // Check GPS service
      bool serviceEnabled =
      await Geolocator.isLocationServiceEnabled();
      if(!serviceEnabled){
        return null;
      }
      // Check permission
      LocationPermission permission =
      await Geolocator.checkPermission();
      if(permission == LocationPermission.denied){
        permission =
        await Geolocator.requestPermission();
      }
      if(permission == LocationPermission.denied){
        return null;
      }
      if(permission == LocationPermission.deniedForever){
        return null;
      }
      // Get current location
      Position position =
      await Geolocator.getCurrentPosition(
        locationSettings:
        const LocationSettings(
          accuracy:
          LocationAccuracy.high,
          distanceFilter:
          10,
        ),
      );
      return position;
    }
    catch(e){
      print(
          "Location Error: $e"
      );
      return null;
    }
  }
}