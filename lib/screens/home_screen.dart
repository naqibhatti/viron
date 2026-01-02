import 'package:flutter/material.dart';
import 'map_screen.dart';
import 'feed_screen.dart';
import 'profile_screen.dart';
import 'add_mood_screen.dart';
import '../widgets/pill_toggle.dart';
import '../widgets/glass_bottom_nav.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isMapView = true;
  int _currentNavIndex = 0;
  bool _isBottomNavVisible = true;
  ScrollController? _scrollController;
  double _lastScrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController!.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController?.removeListener(_handleScroll);
    _scrollController?.dispose();
    super.dispose();
  }

  void _handleScroll() {
    // Don't hide on map view
    if (_currentNavIndex == 0 && _isMapView) {
      if (!_isBottomNavVisible) {
        setState(() {
          _isBottomNavVisible = true;
        });
      }
      return;
    }

    if (_scrollController == null || !_scrollController!.hasClients || !_scrollController!.hasListeners) {
      return;
    }

    try {
      final currentOffset = _scrollController!.offset;
      final scrollDelta = currentOffset - _lastScrollOffset;

      // iOS-like behavior: hide when scrolling down past threshold, show when scrolling up
      if (scrollDelta > 8 && currentOffset > 100) {
        // Scrolling down - hide
        if (_isBottomNavVisible) {
          setState(() {
            _isBottomNavVisible = false;
          });
        }
      } else if (scrollDelta < -5 || currentOffset <= 30) {
        // Scrolling up or near top - show
        if (!_isBottomNavVisible) {
          setState(() {
            _isBottomNavVisible = true;
          });
        }
      }

      _lastScrollOffset = currentOffset;
    } catch (e) {
      // Ignore errors if scroll controller is not properly attached
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Content based on navigation
          _buildCurrentScreen(),
          // Toggle at the top (only show on Home tab)
          if (_currentNavIndex == 0)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: PillToggle(
                    isMapView: _isMapView,
                    onToggle: (isMap) {
                      setState(() {
                        _isMapView = isMap;
                        _isBottomNavVisible = true; // Show when switching views
                        _lastScrollOffset = 0;
                        // Only jump if controller is attached
                        if (_scrollController != null && _scrollController!.hasClients) {
                          try {
                            _scrollController!.jumpTo(0);
                          } catch (e) {
                            // Ignore if not attached
                          }
                        }
                      });
                    },
                  ),
                ),
              ),
            ),
          // Glass bottom navigation
          GlassBottomNav(
            currentIndex: _currentNavIndex,
            onTap: (index) {
              setState(() {
                _currentNavIndex = index;
                _isBottomNavVisible = true; // Show when switching tabs
                _lastScrollOffset = 0;
                // Only jump if controller is attached
                if (_scrollController != null && _scrollController!.hasClients) {
                  try {
                    _scrollController!.jumpTo(0);
                  } catch (e) {
                    // Ignore if not attached
                  }
                }
              });
            },
            isVisible: _isBottomNavVisible,
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentScreen() {
    switch (_currentNavIndex) {
      case 0:
        return _isMapView 
            ? const MapScreen() 
            : FeedScreen(scrollController: _scrollController);
      case 1:
        return AddMoodScreen(scrollController: _scrollController);
      case 2:
        return ProfileScreen(scrollController: _scrollController);
      default:
        return _isMapView 
            ? const MapScreen() 
            : FeedScreen(scrollController: _scrollController);
    }
  }
}

