import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/activity.dart';
import '../data/dummy_data.dart';
import '../widgets/activity_marker.dart';
import '../widgets/activity_card.dart';
import 'activity_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  final List<Activity> _activities = DummyData.getActivities();
  Activity? _selectedActivity;
  bool _mapCreated = false;
  String? _mapError;

  // Default to NYC (where our dummy data is)
  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(40.7589, -73.9851),
    zoom: 13,
  );

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Map
        Container(
          color: Colors.grey[200],
          child: _mapError != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      const Text(
                        'Map Error',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          _mapError!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _mapError = null;
                            _mapCreated = false;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF006E),
                        ),
                        child: const Text('Retry', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                )
              : GoogleMap(
                  initialCameraPosition: _initialPosition,
                  onMapCreated: (GoogleMapController controller) async {
                    _mapController = controller;
                    // Load and apply custom map style
                    await _setMapStyle();
                    setState(() {
                      _mapCreated = true;
                    });
                  },
                  onCameraMoveStarted: () {
                    if (!_mapCreated) {
                      setState(() {
                        _mapCreated = true;
                      });
                    }
                  },
                  markers: _buildMarkers(),
                  mapType: MapType.normal,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  // Add these to help with map rendering
                  compassEnabled: true,
                  mapToolbarEnabled: false,
                  rotateGesturesEnabled: true,
                  scrollGesturesEnabled: true,
                  tiltGesturesEnabled: true,
                  zoomGesturesEnabled: true,
                ),
        ),
        // Selected Activity Card
        if (_selectedActivity != null)
          Positioned(
            bottom: 20,
            left: 16,
            right: 16,
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ActivityDetailScreen(
                      activity: _selectedActivity!,
                    ),
                  ),
                );
              },
              child: ActivityCard(
                activity: _selectedActivity!,
                onTap: () {},
              ),
            ),
          ),
      ],
    );
  }

  Set<Marker> _buildMarkers() {
    return _activities.map((activity) {
      final isSelected = _selectedActivity?.id == activity.id;
      return Marker(
        markerId: MarkerId(activity.id),
        position: LatLng(activity.latitude, activity.longitude),
        onTap: () {
          setState(() {
            _selectedActivity = activity;
          });
          _mapController?.animateCamera(
            CameraUpdate.newLatLngZoom(
              LatLng(activity.latitude, activity.longitude),
              15,
            ),
          );
        },
        icon: BitmapDescriptor.defaultMarkerWithHue(
          _getMarkerHue(activity.category),
        ),
      );
    }).toSet();
  }

  double _getMarkerHue(String category) {
    switch (category) {
      case 'Food & Drink':
        return BitmapDescriptor.hueRed;
      case 'Arts & Culture':
        return BitmapDescriptor.hueViolet;
      case 'Sports & Recreation':
        return BitmapDescriptor.hueBlue;
      case 'Shopping':
        return BitmapDescriptor.hueYellow;
      case 'Nightlife':
        return BitmapDescriptor.hueMagenta;
      case 'Entertainment':
        return BitmapDescriptor.hueOrange;
      default:
        return BitmapDescriptor.hueAzure;
    }
  }

  Future<void> _setMapStyle() async {
    try {
      final String styleString = await rootBundle.loadString('lib/data/map_style.json');
      await _mapController?.setMapStyle(styleString);
    } catch (e) {
      // If style loading fails, map will use default style
      debugPrint('Error loading map style: $e');
    }
  }
}

