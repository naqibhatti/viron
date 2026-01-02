import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/activity.dart';

class MarkerHelper {
  // Cache for marker icons to avoid regenerating them
  static final Map<String, BitmapDescriptor> _iconCache = {};

  /// Creates a custom marker icon based on activity type
  static Future<BitmapDescriptor> createCustomMarkerIcon(
    ActivityType activityType, {
    bool isSelected = false,
  }) async {
    final cacheKey = '${activityType}_${isSelected}';
    
    if (_iconCache.containsKey(cacheKey)) {
      return _iconCache[cacheKey]!;
    }

    // Draw marker directly based on activity type
    BitmapDescriptor icon;
    switch (activityType) {
      case ActivityType.party:
        icon = await _drawPartyMarker(isSelected);
        break;
      case ActivityType.openToMeet:
        icon = await _drawOpenToMeetMarker(isSelected);
        break;
      case ActivityType.findingPlayers:
        icon = await _drawFindingPlayersMarker(isSelected);
        break;
      default:
        icon = await _drawDefaultMarker(isSelected);
    }
    
    _iconCache[cacheKey] = icon;
    return icon;
  }

  /// Draws a party marker
  static Future<BitmapDescriptor> _drawPartyMarker(bool isSelected) async {
    final size = isSelected ? 60.0 : 50.0;
    
    return _drawMarkerIcon(
      size: size,
      color: const Color(0xFFFF006E),
      icon: '🎉',
      borderWidth: isSelected ? 4 : 3,
      shadowOpacity: 0.4,
      shadowBlur: isSelected ? 20 : 15,
      shadowSpread: isSelected ? 5 : 3,
    );
  }

  /// Draws an "Open to Meet" marker
  static Future<BitmapDescriptor> _drawOpenToMeetMarker(bool isSelected) async {
    final size = isSelected ? 60.0 : 50.0;
    
    return _drawMarkerIcon(
      size: size,
      color: const Color(0xFF3A86FF),
      icon: '?',
      borderWidth: isSelected ? 4 : 3,
      shadowOpacity: 0.4,
      shadowBlur: isSelected ? 12 : 8,
      shadowSpread: isSelected ? 2 : 1,
      iconStyle: const TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  /// Draws a "Finding Players" marker for sports
  static Future<BitmapDescriptor> _drawFindingPlayersMarker(bool isSelected) async {
    final size = isSelected ? 60.0 : 50.0;
    
    return _drawMarkerIcon(
      size: size,
      color: const Color(0xFF06FFA5),
      icon: '⚽',
      borderWidth: isSelected ? 4 : 3,
      shadowOpacity: 0.4,
      shadowBlur: isSelected ? 12 : 8,
      shadowSpread: isSelected ? 2 : 1,
    );
  }

  /// Draws a default marker
  static Future<BitmapDescriptor> _drawDefaultMarker(bool isSelected) async {
    final size = isSelected ? 60.0 : 50.0;
    
    return _drawMarkerIcon(
      size: size,
      color: const Color(0xFF8338EC),
      icon: '📍',
      borderWidth: isSelected ? 4 : 3,
      shadowOpacity: 0.4,
      shadowBlur: isSelected ? 12 : 8,
      shadowSpread: isSelected ? 2 : 1,
    );
  }

  /// Draws a marker icon directly on canvas
  static Future<BitmapDescriptor> _drawMarkerIcon({
    required double size,
    required Color color,
    required String icon,
    double borderWidth = 3,
    double shadowOpacity = 0.4,
    double shadowBlur = 8,
    double shadowSpread = 1,
    Offset iconOffset = Offset.zero,
    TextStyle? iconStyle,
  }) async {
    final pixelRatio = 3.0;
    final canvasSize = size * pixelRatio;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, canvasSize, canvasSize),
    );
    
    final center = Offset(canvasSize / 2, canvasSize / 2);
    final radius = (size / 2) * pixelRatio;
    final shadowRadius = radius + (shadowSpread * pixelRatio);

    // Draw shadow
    final shadowPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = color.withOpacity(shadowOpacity)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, shadowBlur * pixelRatio);
    canvas.drawCircle(center, shadowRadius, shadowPaint);

    // Draw circle
    final paint = Paint()..style = PaintingStyle.fill;
    paint.color = color;
    canvas.drawCircle(center, radius, paint);

    // Draw border
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white
      ..strokeWidth = borderWidth * pixelRatio;
    canvas.drawCircle(center, radius, borderPaint);

    // Draw icon (emoji or text)
    final effectiveIconStyle = iconStyle ?? TextStyle(
      fontSize: (size * 0.5) * pixelRatio,
      color: Colors.white,
    );
    
    final textPainter = TextPainter(
      text: TextSpan(
        text: icon,
        style: effectiveIconStyle,
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2 + (iconOffset.dx * pixelRatio),
        center.dy - textPainter.height / 2 + (iconOffset.dy * pixelRatio),
      ),
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(canvasSize.toInt(), canvasSize.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final uint8List = byteData!.buffer.asUint8List();

    return BitmapDescriptor.fromBytes(uint8List);
  }

  /// Clears the icon cache
  static void clearCache() {
    _iconCache.clear();
  }
}

