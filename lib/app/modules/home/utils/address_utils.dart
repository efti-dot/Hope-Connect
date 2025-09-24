import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

Future<String> fetchUserAddress() async {
  try {
    Position position = await _getCurrentPosition();
    print('user position: ${position.latitude} , ${position.longitude}');

    String address = await getAddressFromLatLng(position);


    print("User Address: $address");
    print("Coordinates: ${position.latitude}, ${position.longitude}");
    return address;
    // Now you can send this address or lat/lng to GPT or Google Places API
    // to suggest nearby places
  } catch (e) {
    print("Error: $e");
    return 'no address found';
    // Handle specific errors, such as location service off, permission issues, etc.
  }
}

Future<String> getAddressFromLatLng(Position position) async {
  try {
    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );
    print(position.toString());

    if (placemarks.isEmpty) {
      return "Address not found";
    }

    Placemark place = placemarks[0];
    return "${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}";
  } catch (e) {
    print("Error fetching address: $e");
    return "Error fetching address";
  }
}

Future<Position> _getCurrentPosition() async {
  bool serviceEnabled;
  LocationPermission permission;

  // Check if location services are enabled
  serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    return Future.error('Location services are disabled.');
  }

  // Check permission
  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      return Future.error('Location permissions are denied');
    }
  }

  if (permission == LocationPermission.deniedForever) {
    return Future.error('Location permissions are permanently denied, cannot request.');
  }

  // Get current position
  return await Geolocator.getCurrentPosition(
    locationSettings: AndroidSettings(accuracy: LocationAccuracy.best, forceLocationManager: true, ),
  );
}