import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/chat_model.dart';
import '../services/mock_data_service.dart';

class PlayerProvider extends ChangeNotifier {
  List<UserModel> _players = [];
  List<UserModel> _filteredPlayers = [];
  List<UserModel> _connections = [];
  List<ConnectionRequest> _connectionRequests = [];
  bool _isLoading = false;
  String _selectedSport = 'All';
  String _selectedSkillLevel = 'All';
  String _selectedCity = 'All';
  String _selectedArea = 'All';
  String _sortBy = 'distance'; // distance, rating, activity
  double _maxDistance = 50.0; // km

  List<UserModel> get players => _filteredPlayers.isEmpty && _selectedSport == 'All' && _selectedCity == 'All' ? _players : _filteredPlayers;
  List<UserModel> get allPlayers => _players;
  List<UserModel> get connections => _connections;
  List<ConnectionRequest> get connectionRequests => _connectionRequests;
  bool get isLoading => _isLoading;
  
  // Current user ID for filtering incoming requests
  String _currentUserId = '';
  
  void setCurrentUserId(String id) {
    _currentUserId = id;
    notifyListeners();
  }
  
  // Get incoming connection requests for current user
  List<ConnectionRequest> get incomingRequests {
    // In a real app, filter by toUserId == currentUserId
    // For demo, show all pending requests
    return _connectionRequests.where((r) => r.status == 'pending').toList();
  }
  
  // Get count of pending incoming requests
  int get pendingRequestsCount => incomingRequests.length;
  String get selectedSport => _selectedSport;
  String get selectedSkillLevel => _selectedSkillLevel;
  String get selectedCity => _selectedCity;
  String get selectedArea => _selectedArea;
  String get sortBy => _sortBy;
  double get maxDistance => _maxDistance;

  Future<void> loadPlayers() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));
    _players = MockDataService.getUsers();
    _filteredPlayers = List.from(_players);
    
    // Add some mock incoming connection requests for demo
    if (_connectionRequests.isEmpty && _players.length > 2) {
      _connectionRequests = [
        ConnectionRequest(
          id: 'req_1',
          fromUserId: _players[0].id,
          fromUserName: _players[0].name,
          fromUserImage: _players[0].profileImage,
          toUserId: 'current_user',
          status: 'pending',
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          message: 'Hey! I play badminton at Koramangala courts. Would love to play together!',
        ),
        ConnectionRequest(
          id: 'req_2',
          fromUserId: _players[1].id,
          fromUserName: _players[1].name,
          fromUserImage: _players[1].profileImage,
          toUserId: 'current_user',
          status: 'pending',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ];
    }

    _isLoading = false;
    notifyListeners();
  }

  void filterBySport(String sport) {
    _selectedSport = sport;
    _applyFilters();
  }

  void filterBySkillLevel(String level) {
    _selectedSkillLevel = level;
    _applyFilters();
  }

  void filterByCity(String city) {
    _selectedCity = city;
    _selectedArea = 'All'; // Reset area when city changes
    _applyFilters();
  }

  void filterByArea(String area) {
    _selectedArea = area;
    _applyFilters();
  }

  void setMaxDistance(double distance) {
    _maxDistance = distance;
    _applyFilters();
  }

  void setSortBy(String sort) {
    _sortBy = sort;
    _applyFilters();
  }

  void clearFilters() {
    _selectedSport = 'All';
    _selectedSkillLevel = 'All';
    _selectedCity = 'All';
    _selectedArea = 'All';
    _maxDistance = 50.0;
    _sortBy = 'distance';
    _filteredPlayers = List.from(_players);
    notifyListeners();
  }

  int get activeFilterCount {
    int count = 0;
    if (_selectedSport != 'All') count++;
    if (_selectedSkillLevel != 'All') count++;
    if (_selectedCity != 'All') count++;
    if (_selectedArea != 'All') count++;
    if (_maxDistance != 50.0) count++;
    return count;
  }

  void _applyFilters() {
    _filteredPlayers = _players.where((player) {
      // Sport filter
      bool sportMatch = _selectedSport == 'All' || 
          player.favoriteSports.contains(_selectedSport);
      
      // Skill level filter
      bool skillMatch = _selectedSkillLevel == 'All' || 
          player.skillLevel == _selectedSkillLevel;
      
      // Location filter - check if player location contains city or area
      bool locationMatch = true;
      if (_selectedCity != 'All') {
        locationMatch = player.location.toLowerCase().contains(_selectedCity.toLowerCase());
      }
      if (_selectedArea != 'All' && locationMatch) {
        locationMatch = player.location.toLowerCase().contains(_selectedArea.toLowerCase());
      }
      
      return sportMatch && skillMatch && locationMatch;
    }).toList();

    // Apply sorting
    switch (_sortBy) {
      case 'rating':
        _filteredPlayers.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'activity':
        _filteredPlayers.sort((a, b) => b.gamesPlayed.compareTo(a.gamesPlayed));
        break;
      case 'name':
        _filteredPlayers.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'distance':
      default:
        // Mock distance sorting - in real app would calculate actual distance
        _filteredPlayers.shuffle();
        break;
    }

    notifyListeners();
  }

  void searchPlayers(String query) {
    if (query.isEmpty) {
      _applyFilters(); // Re-apply filters instead of showing all
    } else {
      _filteredPlayers = _players.where((player) {
        bool matchesQuery = player.name.toLowerCase().contains(query.toLowerCase()) ||
            player.location.toLowerCase().contains(query.toLowerCase()) ||
            player.favoriteSports.any((sport) => sport.toLowerCase().contains(query.toLowerCase()));
        
        // Also apply existing filters
        bool sportMatch = _selectedSport == 'All' || player.favoriteSports.contains(_selectedSport);
        bool skillMatch = _selectedSkillLevel == 'All' || player.skillLevel == _selectedSkillLevel;
        
        return matchesQuery && sportMatch && skillMatch;
      }).toList();
    }
    notifyListeners();
  }

  // Get players by location for nearby feature
  List<UserModel> getPlayersByLocation(String city, String area) {
    return _players.where((player) {
      if (area != 'All Areas') {
        return player.location.toLowerCase().contains(area.toLowerCase());
      }
      return player.location.toLowerCase().contains(city.toLowerCase());
    }).toList();
  }

  // Get online players (mock)
  List<UserModel> get onlinePlayers {
    // In real app, this would filter by actual online status
    return _players.take((_players.length * 0.4).round()).toList();
  }

  // Get players looking to play (mock - recently active)
  List<UserModel> get lookingToPlayPlayers {
    return _players.where((p) => p.gamesPlayed > 5).take(6).toList();
  }

  Future<bool> sendConnectionRequest(String fromUserId, String fromUserName, String? fromUserImage, String toUserId, {String? message}) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final request = ConnectionRequest(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      fromUserId: fromUserId,
      fromUserName: fromUserName,
      fromUserImage: fromUserImage,
      toUserId: toUserId,
      status: 'pending',
      createdAt: DateTime.now(),
      message: message,
    );

    _connectionRequests.add(request);

    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<void> acceptConnectionRequest(String requestId) async {
    final index = _connectionRequests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      final request = _connectionRequests[index];
      final playerIndex = _players.indexWhere((p) => p.id == request.fromUserId);
      if (playerIndex != -1) {
        _connections.add(_players[playerIndex]);
      }
      _connectionRequests.removeAt(index);
      notifyListeners();
    }
  }

  Future<void> rejectConnectionRequest(String requestId) async {
    _connectionRequests.removeWhere((r) => r.id == requestId);
    notifyListeners();
  }

  bool isConnected(String playerId) {
    return _connections.any((p) => p.id == playerId);
  }

  bool hasPendingRequest(String playerId) {
    return _connectionRequests.any((r) => r.toUserId == playerId && r.status == 'pending');
  }
}
