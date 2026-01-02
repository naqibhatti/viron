enum ActivityType {
  party,
  openToMeet,
  findingPlayers,
  other,
}

class Activity {
  final String id;
  final String title;
  final String description;
  final double latitude;
  final double longitude;
  final String category;
  final String username;
  final String userAvatar;
  final DateTime timestamp;
  final String imageUrl;
  final int likes;
  final int comments;
  final String address;
  final ActivityType activityType;

  Activity({
    required this.id,
    required this.title,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.category,
    required this.username,
    required this.userAvatar,
    required this.timestamp,
    required this.imageUrl,
    required this.likes,
    required this.comments,
    required this.address,
    this.activityType = ActivityType.other,
  });
}

