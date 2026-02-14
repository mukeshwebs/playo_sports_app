import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/mock_data_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isLoggedIn = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;

  Future<void> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    if (_isLoggedIn) {
      // Load user from mock data
      _currentUser = MockDataService.getUsers().first;
    }
    notifyListeners();
  }

  Future<bool> login(String phone) async {
    _isLoading = true;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> verifyOtp(String otp) async {
    _isLoading = true;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    if (otp == '123456') {
      _currentUser = MockDataService.getUsers().first;
      _isLoggedIn = true;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      
      _isLoading = false;
      notifyListeners();
      return true;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String phone,
    required List<String> sports,
    required String skillLevel,
    required String city,
  }) async {
    _isLoading = true;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    _currentUser = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
      phone: phone,
      favoriteSports: sports,
      skillLevel: skillLevel,
      location: city,
      joinedDate: DateTime.now(),
    );

    _isLoggedIn = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);

    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);

    _currentUser = null;
    _isLoggedIn = false;

    _isLoading = false;
    notifyListeners();
  }

  void updateUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? location,
    String? bio,
    String? skillLevel,
    List<String>? favoriteSports,
    String? profileImage,
  }) async {
    if (_currentUser == null) return;

    _isLoading = true;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 500));

    _currentUser = UserModel(
      id: _currentUser!.id,
      name: name ?? _currentUser!.name,
      email: email ?? _currentUser!.email,
      phone: _currentUser!.phone,
      profileImage: profileImage ?? _currentUser!.profileImage,
      favoriteSports: favoriteSports ?? _currentUser!.favoriteSports,
      skillLevel: skillLevel ?? _currentUser!.skillLevel,
      location: location ?? _currentUser!.location,
      karmaPoints: _currentUser!.karmaPoints,
      gamesPlayed: _currentUser!.gamesPlayed,
      gamesHosted: _currentUser!.gamesHosted,
      rating: _currentUser!.rating,
      isVerified: _currentUser!.isVerified,
      joinedDate: _currentUser!.joinedDate,
      bio: bio ?? _currentUser!.bio,
    );

    _isLoading = false;
    notifyListeners();
  }
}
