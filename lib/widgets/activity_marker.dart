import 'package:flutter/material.dart';
import '../models/activity.dart';

class ActivityMarker extends StatelessWidget {
  final Activity activity;
  final bool isSelected;

  const ActivityMarker({
    super.key,
    required this.activity,
    this.isSelected = false,
  });

  Color get categoryColor {
    switch (activity.category) {
      case 'Food & Drink':
        return const Color(0xFFFF006E);
      case 'Arts & Culture':
        return const Color(0xFF8338EC);
      case 'Sports & Recreation':
        return const Color(0xFF3A86FF);
      case 'Shopping':
        return const Color(0xFFFFBE0B);
      case 'Nightlife':
        return const Color(0xFFFF006E);
      case 'Entertainment':
        return const Color(0xFF8338EC);
      default:
        return const Color(0xFF3A86FF);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isSelected ? 60 : 50,
      height: isSelected ? 60 : 50,
      decoration: BoxDecoration(
        color: categoryColor,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white,
          width: isSelected ? 4 : 3,
        ),
        boxShadow: [
          BoxShadow(
            color: categoryColor.withOpacity(0.4),
            blurRadius: isSelected ? 12 : 8,
            spreadRadius: isSelected ? 2 : 1,
          ),
        ],
      ),
      child: Center(
        child: Text(
          activity.userAvatar,
          style: TextStyle(
            fontSize: isSelected ? 28 : 24,
          ),
        ),
      ),
    );
  }
}

