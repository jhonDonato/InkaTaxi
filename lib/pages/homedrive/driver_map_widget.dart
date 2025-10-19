import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class DriverMapWidget extends StatefulWidget {
  final bool isOnline;
  final bool hasActiveRide;
  final Map<String, dynamic>? currentRide;
  final VoidCallback onToggleOnline;
  final Function(Map<String, dynamic>) onRideAccepted;
  final VoidCallback onRideCompleted;
  final Function(bool)? onLoadingStateChanged;

  const DriverMapWidget({
    super.key,
    required this.isOnline,
    required this.hasActiveRide,
    this.currentRide,
    required this.onToggleOnline,
    required this.onRideAccepted,
    required this.onRideCompleted,
    this.onLoadingStateChanged,
  });

  @override
  State<DriverMapWidget> createState() => _DriverMapWidgetState();
}

class _DriverMapWidgetState extends State<DriverMapWidget> {
  @override
  Widget build(BuildContext context) {
    return GoogleMap(
      initialCameraPosition: const CameraPosition(
        target: LatLng(-7.161249, -78.510796), // Cajamarca, Perú
        zoom: 14,
      ),
      myLocationEnabled: true,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      onMapCreated: (GoogleMapController controller) {
        widget.onLoadingStateChanged?.call(false);
      },
    );
  }
}