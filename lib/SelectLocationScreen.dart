import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class SelectLocationScreen extends StatefulWidget {
  static const routeName = "select_location";

  const SelectLocationScreen({super.key});

  @override
  State<SelectLocationScreen> createState() =>
      _SelectLocationScreenState();
}

class _SelectLocationScreenState
    extends State<SelectLocationScreen> {

  LatLng? _selectedLocation;
  GoogleMapController? _mapController;

  static const CameraPosition _initialPosition =
  CameraPosition(
    target: LatLng(31.435658, 31.674627),
    zoom: 14,
  );

  // 🔥 فانكشن موحدة تجيب الموقع وترجعه
  Future<void> _sendCurrentLocation() async {
    LocationPermission permission =
    await Geolocator.requestPermission();

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Location permission denied")),
      );
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    print("LAT: ${position.latitude}");
    print("LNG: ${position.longitude}");

    LatLng current = LatLng(
      position.latitude,
      position.longitude,
    );

    List<Placemark> placemarks =
    await placemarkFromCoordinates(
      current.latitude,
      current.longitude,
    );

    final place = placemarks.first;

    String address =
        "${place.street}, ${place.locality}, ${place.country}";

    Navigator.pop(context, {
      'lat': current.latitude,
      'lng': current.longitude,
      'address': address,
    });
  }

  // 🔥 فانكشن للكونفيرم (لو مختار مكان بإيدك)
  Future<void> _confirmSelectedLocation() async {
    LatLng finalLocation;

    if (_selectedLocation == null) {
      // لو مختارش حاجة → هات الحالي
      await _sendCurrentLocation();
      return;
    } else {
      finalLocation = _selectedLocation!;
    }

    List<Placemark> placemarks =
    await placemarkFromCoordinates(
      finalLocation.latitude,
      finalLocation.longitude,
    );

    final place = placemarks.first;

    String address =
        "${place.street}, ${place.locality}, ${place.country}";

    Navigator.pop(context, {
      'lat': finalLocation.latitude,
      'lng': finalLocation.longitude,
      'address': address,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Location")),
      body: Stack(
        children: [

          // 🗺️ الماب
          GoogleMap(
            initialCameraPosition: _initialPosition,
            myLocationEnabled: true,

            onMapCreated: (controller) {
              _mapController = controller;
            },

            onTap: (LatLng position) {
              setState(() {
                _selectedLocation = position;
              });

              _mapController?.animateCamera(
                CameraUpdate.newLatLng(position),
              );
            },

            markers: _selectedLocation == null
                ? {}
                : {
              Marker(
                markerId: const MarkerId("selected"),
                position: _selectedLocation!,
              ),
            },
          ),

          // 📍 زرار الموقع الحالي (🔥 ده المهم)
          Positioned(
            bottom: 120,
            right: 20,
            child: FloatingActionButton(
              onPressed: _sendCurrentLocation,
              child: const Icon(Icons.my_location),
            ),
          ),

          // ✅ زرار الكونفيرم
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: ElevatedButton(
              onPressed: _confirmSelectedLocation,
              child: const Text("Confirm Location"),
            ),
          ),
        ],
      ),
    );
  }
}