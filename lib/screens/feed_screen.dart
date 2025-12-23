import 'package:flutter/material.dart';
import '../models/activity.dart';
import '../data/dummy_data.dart';
import '../widgets/activity_card.dart';
import 'activity_detail_screen.dart';

class FeedScreen extends StatelessWidget {
  final ScrollController? scrollController;

  const FeedScreen({
    super.key,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final List<Activity> activities = DummyData.getActivities();

    return Container(
      color: const Color(0xFFF8F9FA),
      child: SafeArea(
        child: Column(
          children: [
            // Header (with space for toggle)
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 80.0, 16.0, 16.0),
              child: Row(
                children: [
                  const Text(
                    'Feed',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -1,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF006E).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${activities.length} activities',
                      style: const TextStyle(
                        color: Color(0xFFFF006E),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
                  return ActivityCard(
                    activity: activities[index],
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ActivityDetailScreen(
                            activity: activities[index],
                          ),
                        ),
                      );
                    },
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

