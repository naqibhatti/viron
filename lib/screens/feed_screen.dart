import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animations/animations.dart';
import '../models/activity.dart';
import '../data/dummy_data.dart';
import '../widgets/feed_activity_card.dart';
import '../providers/theme_provider.dart';
import 'activity_detail_screen.dart';

class FeedScreen extends StatelessWidget {
  final ScrollController? scrollController;

  const FeedScreen({
    super.key,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final List<Activity> activities = DummyData.getActivities();
    final bgColor = isDarkMode ? const Color(0xFF1A1A1A) : const Color(0xFFF8F9FA);
    final textColor = isDarkMode ? Colors.white : const Color(0xFF1A1A1A);

    return Container(
      color: bgColor,
      child: SafeArea(
        child: Column(
          children: [
            // Header (with space for toggle)
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 80.0, 16.0, 16.0),
              child: Row(
                children: [
                  Text(
                    'Feed',
                    style: GoogleFonts.comicNeue(
                      color: textColor,
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1,
                    ),
                  ),
                  const Spacer(),
                  // Theme Toggle
                  IconButton(
                    icon: Icon(
                      isDarkMode ? Icons.light_mode : Icons.dark_mode,
                      color: textColor,
                    ),
                    onPressed: () {
                      themeProvider.toggleTheme();
                    },
                  ),
                ],
              ),
            ),
            // Activity List
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: activities.length,
                itemBuilder: (context, index) {
                  return TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0.0, end: 1.0),
                    duration: Duration(milliseconds: 300 + (index * 50)),
                    curve: Curves.easeOut,
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, 20 * (1 - value)),
                          child: child,
                        ),
                      );
                    },
                    child: FeedActivityCard(
                      activity: activities[index],
                      isDarkMode: isDarkMode,
                      onTap: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) =>
                                ActivityDetailScreen(
                              activity: activities[index],
                            ),
                            transitionsBuilder: (context, animation, secondaryAnimation, child) {
                              return SharedAxisTransition(
                                animation: animation,
                                secondaryAnimation: secondaryAnimation,
                                transitionType: SharedAxisTransitionType.scaled,
                                child: child,
                              );
                            },
                            transitionDuration: const Duration(milliseconds: 300),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

