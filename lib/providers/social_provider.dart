import 'package:flutter/foundation.dart';
import '../models/buddy_post_model.dart';
import '../models/story_model.dart';

class SocialProvider with ChangeNotifier {
  List<BuddyPostModel> _buddyPosts = [];
  List<StoryModel> _stories = [];
  bool _isLoading = false;
  String? _error;

  List<BuddyPostModel> get buddyPosts => _buddyPosts;
  List<StoryModel> get stories => _stories.where((s) => !s.isExpired).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  SocialProvider() {
    _loadMockData();
  }

  void _loadMockData() {
    final now = DateTime.now();
    
    // Mock buddy posts
    _buddyPosts = [
      BuddyPostModel(
        id: 'bp1',
        userId: '2',
        userName: 'Priya Patel',
        sport: 'Badminton',
        title: 'Looking for doubles partner 🏸',
        description: 'Regular player looking for a female partner for weekend doubles. I play at intermediate level and prefer morning sessions.',
        genderPreference: GenderPreference.femaleOnly,
        skillLevel: 'Intermediate',
        isFree: false,
        pricePerSession: 150,
        area: 'Indiranagar',
        city: 'Bangalore',
        preferredDays: ['Saturday', 'Sunday'],
        preferredTime: 'Morning',
        interestedCount: 8,
        commentsCount: 3,
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      BuddyPostModel(
        id: 'bp2',
        userId: '3',
        userName: 'Arjun Nair',
        sport: 'Football',
        title: 'Need players for 5-a-side ⚽',
        description: 'Starting a regular football group. Looking for committed players who can play twice a week. All skill levels welcome!',
        genderPreference: GenderPreference.all,
        skillLevel: 'All Levels',
        isFree: true,
        area: 'HSR Layout',
        city: 'Bangalore',
        preferredDays: ['Tuesday', 'Thursday'],
        preferredTime: 'Evening',
        interestedCount: 15,
        commentsCount: 7,
        createdAt: now.subtract(const Duration(hours: 12)),
      ),
      BuddyPostModel(
        id: 'bp3',
        userId: '5',
        userName: 'Vikram Singh',
        sport: 'Cricket',
        title: 'Cricket practice partner needed 🏏',
        description: 'Former district player looking for serious cricketers to practice with. Nets session twice a week.',
        genderPreference: GenderPreference.maleOnly,
        skillLevel: 'Advanced',
        isFree: false,
        pricePerSession: 200,
        area: 'Koramangala',
        city: 'Bangalore',
        preferredDays: ['Monday', 'Wednesday', 'Friday'],
        preferredTime: 'Morning',
        interestedCount: 12,
        commentsCount: 5,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      BuddyPostModel(
        id: 'bp4',
        userId: '4',
        userName: 'Sneha Reddy',
        sport: 'Tennis',
        title: 'Tennis buddy for beginners 🎾',
        description: 'Just started learning tennis! Looking for someone at similar level to practice and learn together. No pressure, just fun!',
        genderPreference: GenderPreference.femaleOnly,
        skillLevel: 'Beginner',
        isFree: true,
        area: 'Whitefield',
        city: 'Bangalore',
        preferredDays: ['Saturday'],
        preferredTime: 'Afternoon',
        interestedCount: 6,
        commentsCount: 2,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      BuddyPostModel(
        id: 'bp5',
        userId: '7',
        userName: 'Karthik Kumar',
        sport: 'Basketball',
        title: '3v3 Basketball crew 🏀',
        description: 'Building a 3v3 team for weekend games and tournaments. Need players who can commit to regular practice.',
        genderPreference: GenderPreference.all,
        skillLevel: 'Intermediate',
        isFree: false,
        pricePerSession: 100,
        area: 'Electronic City',
        city: 'Bangalore',
        preferredDays: ['Saturday', 'Sunday'],
        preferredTime: 'Evening',
        interestedCount: 9,
        commentsCount: 4,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
    ];

    // Mock stories
    _stories = [
      StoryModel.playingNow(
        userId: '2',
        userName: 'Priya Patel',
        sport: 'Badminton',
        location: 'Indiranagar Sports Complex',
      ),
      StoryModel.lookingForPlayers(
        userId: '3',
        userName: 'Arjun Nair',
        sport: 'Football',
        location: 'HSR Layout Ground',
        text: 'Need 2 more for today\'s game!',
      ),
      StoryModel.highlight(
        userId: '5',
        userName: 'Vikram Singh',
        sport: 'Cricket',
        text: 'What a match! 🔥 50 runs today',
      ),
      StoryModel.playingNow(
        userId: '7',
        userName: 'Karthik Kumar',
        sport: 'Basketball',
        location: 'Hoops Arena',
      ),
      StoryModel.lookingForPlayers(
        userId: '1',
        userName: 'Rahul Sharma',
        sport: 'Badminton',
        text: 'Anyone up for a quick game?',
      ),
    ];

    notifyListeners();
  }

  // Buddy Posts methods
  Future<void> createBuddyPost(BuddyPostModel post) async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));
      _buddyPosts.insert(0, post);
      _error = null;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteBuddyPost(String postId) async {
    _buddyPosts.removeWhere((post) => post.id == postId);
    notifyListeners();
  }

  Future<void> showInterest(String postId, [String? userId]) async {
    final currentUserId = userId ?? 'current_user';
    final index = _buddyPosts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final post = _buddyPosts[index];
      if (!post.interestedUserIds.contains(currentUserId)) {
        _buddyPosts[index] = post.copyWith(
          interestedCount: post.interestedCount + 1,
          interestedUserIds: [...post.interestedUserIds, currentUserId],
        );
        notifyListeners();
      }
    }
  }

  Future<void> removeInterest(String postId, [String? userId]) async {
    final currentUserId = userId ?? 'current_user';
    final index = _buddyPosts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final post = _buddyPosts[index];
      if (post.interestedUserIds.contains(currentUserId)) {
        _buddyPosts[index] = post.copyWith(
          interestedCount: post.interestedCount - 1,
          interestedUserIds: post.interestedUserIds.where((id) => id != currentUserId).toList(),
        );
        notifyListeners();
      }
    }
  }

  List<BuddyPostModel> getBuddyPostsBySport(String sport) {
    if (sport == 'All') return _buddyPosts;
    return _buddyPosts.where((p) => p.sport == sport).toList();
  }

  List<BuddyPostModel> getBuddyPostsByUser(String userId) {
    return _buddyPosts.where((p) => p.userId == userId).toList();
  }

  // Stories methods
  Future<void> createStory(StoryModel story) async {
    _stories.insert(0, story);
    notifyListeners();
  }

  Future<void> deleteStory(String storyId) async {
    _stories.removeWhere((s) => s.id == storyId);
    notifyListeners();
  }

  Future<void> markStoryViewed(String storyId, [String? userId]) async {
    final currentUserId = userId ?? 'current_user';
    final index = _stories.indexWhere((s) => s.id == storyId);
    if (index != -1) {
      final story = _stories[index];
      if (!story.viewedByIds.contains(currentUserId)) {
        _stories[index] = story.copyWith(
          viewCount: story.viewCount + 1,
          viewedByIds: [...story.viewedByIds, currentUserId],
        );
        notifyListeners();
      }
    }
  }

  List<StoryModel> getStoriesByUser(String userId) {
    return _stories.where((s) => s.userId == userId && !s.isExpired).toList();
  }

  bool userHasActiveStory(String userId) {
    return _stories.any((s) => s.userId == userId && !s.isExpired);
  }

  // Clean up expired stories
  void cleanupExpiredStories() {
    _stories.removeWhere((s) => s.isExpired);
    notifyListeners();
  }
}
