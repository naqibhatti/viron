import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/activity.dart';

class FeedActivityCard extends StatelessWidget {
  final Activity activity;
  final VoidCallback onTap;
  final bool isDarkMode;

  const FeedActivityCard({
    super.key,
    required this.activity,
    required this.onTap,
    required this.isDarkMode,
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

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(activity.timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'just now';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardBg = isDarkMode ? const Color(0xFF2A2A2A) : Colors.white;
    final textPrimary = isDarkMode ? Colors.white : const Color(0xFF1A1A1A);
    final textSecondary = isDarkMode ? Colors.grey[400] : Colors.grey[600];

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Author Profile Section
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: categoryColor.withOpacity(0.2),
                    child: Text(
                      activity.userAvatar,
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activity.username,
                          style: GoogleFonts.comicNeue(
                            color: textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          activity.address,
                          style: GoogleFonts.comicNeue(
                            color: textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Follow',
                      style: GoogleFonts.comicNeue(
                        color: const Color(0xFF3A86FF),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Main Image
            Container(
              height: 250,
              width: double.infinity,
              color: categoryColor.withOpacity(0.1),
              child: Stack(
                children: [
                  Center(
                    child: Text(
                      activity.userAvatar,
                      style: const TextStyle(fontSize: 100),
                    ),
                  ),
                ],
              ),
            ),
            // Metadata and Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category and Time
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: categoryColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          activity.category.toUpperCase(),
                          style: GoogleFonts.comicNeue(
                            color: categoryColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Text(
                        timeAgo,
                        style: GoogleFonts.comicNeue(
                          color: textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Headline
                  Text(
                    activity.title,
                    style: GoogleFonts.comicNeue(
                      color: textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Description
                  Text(
                    activity.description,
                    style: GoogleFonts.comicNeue(
                      color: textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      height: 1.5,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  // Engagement Metrics
                  Row(
                    children: [
                      _buildEngagementButton(
                        icon: Icons.favorite_outline,
                        count: activity.likes,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                      const SizedBox(width: 20),
                      _buildEngagementButton(
                        icon: Icons.chat_bubble_outline,
                        count: activity.comments,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                      const SizedBox(width: 20),
                      _buildEngagementButton(
                        icon: Icons.share_outlined,
                        count: 0,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEngagementButton({
    required IconData icon,
    required int count,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 6),
        Text(
          _formatCount(count),
          style: GoogleFonts.comicNeue(
            fontSize: 14,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return count.toString();
  }
}

