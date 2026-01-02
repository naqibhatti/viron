import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/activity.dart';
import '../data/dummy_data.dart';
import '../widgets/activity_marker.dart';
import '../widgets/activity_card.dart';
import '../utils/marker_helper.dart';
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
  Set<Marker> _markers = {};
  PageController? _pageController;
  int _currentPageIndex = 0;
  bool _isPageViewScrolling = false;

  // Default to NYC (where our dummy data is)
  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(40.7589, -73.9851),
    zoom: 13,
  );

  @override
  void initState() {
    super.initState();
    // Initialize markers
    _updateMarkers();
    // Initialize page controller - will be created when first activity is selected
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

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
                  markers: _markers,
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
        // Activity Cards Carousel
        if (_selectedActivity != null && _pageController != null)
          Positioned(
            bottom: 100, // Position above bottom nav (60px height + 20px margin + 20px spacing)
            left: 0,
            right: 0,
            child: SizedBox(
              height: 400, // Approximate height of activity card
              child: PageView.builder(
                controller: _pageController,
                physics: const BouncingScrollPhysics(),
                itemCount: _activities.length,
                onPageChanged: (index) {
                  if (!_isPageViewScrolling) {
                    setState(() {
                      _currentPageIndex = index;
                      _selectedActivity = _activities[index];
                    });
                    _updateMarkers();
                    _animateToActivity(_activities[index]);
                  }
                },
                itemBuilder: (context, index) {
                  final activity = _activities[index];
                  final isCurrentPage = index == _currentPageIndex;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: isCurrentPage ? 0.0 : 1.0, end: 1.0),
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) {
                        return Transform.translate(
                          offset: Offset(0, 50 * (1 - value)),
                          child: Opacity(
                            opacity: value,
                            child: child,
                          ),
                        );
                      },
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            PageRouteBuilder(
                              pageBuilder: (context, animation, secondaryAnimation) =>
                                  ActivityDetailScreen(
                                activity: activity,
                              ),
                              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0.0, 0.1),
                                      end: Offset.zero,
                                    ).animate(CurvedAnimation(
                                      parent: animation,
                                      curve: Curves.easeOutCubic,
                                    )),
                                    child: child,
                                  ),
                                );
                              },
                              transitionDuration: const Duration(milliseconds: 300),
                            ),
                          );
                        },
                        child: ActivityCard(
                          activity: activity,
                          onTap: () {},
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _updateMarkers() async {
    final markers = <Marker>{};
    
    for (final activity in _activities) {
      final isSelected = _selectedActivity?.id == activity.id;
      final icon = await MarkerHelper.createCustomMarkerIcon(
        activity.activityType,
        isSelected: isSelected,
      );
      
      markers.add(
        Marker(
          markerId: MarkerId(activity.id),
          position: LatLng(activity.latitude, activity.longitude),
          onTap: () {
            final index = _activities.indexWhere((a) => a.id == activity.id);
            if (index != -1) {
              // Create page controller if it doesn't exist
              if (_pageController == null) {
                _pageController = PageController(initialPage: index);
              }
              
              setState(() {
                _selectedActivity = activity;
                _currentPageIndex = index;
              });
              
              _isPageViewScrolling = true;
              _pageController!.animateToPage(
                index,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              ).then((_) {
                _isPageViewScrolling = false;
              });
              
              _updateMarkers(); // Update markers when selection changes
              _animateToActivity(activity);
            }
          },
          icon: icon,
        ),
      );
    }
    
    if (mounted) {
      setState(() {
        _markers = markers;
      });
    }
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

  void _animateToActivity(Activity activity) {
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(activity.latitude, activity.longitude),
        15,
      ),
    );
  }
}

