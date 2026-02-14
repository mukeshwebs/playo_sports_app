import 'package:flutter/material.dart';
import '../models/game_model.dart';
import '../services/mock_data_service.dart';

class GameProvider extends ChangeNotifier {
  List<GameModel> _games = [];
  List<GameModel> _filteredGames = [];
  List<GameModel> _myGames = [];
  GameModel? _selectedGame;
  bool _isLoading = false;
  String _selectedSport = 'All';

  List<GameModel> get games => _filteredGames.isEmpty && _selectedSport == 'All' ? _games : _filteredGames;
  List<GameModel> get myGames => _myGames;
  GameModel? get selectedGame => _selectedGame;
  bool get isLoading => _isLoading;
  String get selectedSport => _selectedSport;

  Future<void> loadGames() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));
    _games = MockDataService.getGames();
    _filteredGames = _games;

    _isLoading = false;
    notifyListeners();
  }

  void filterBySport(String sport) {
    _selectedSport = sport;
    if (sport == 'All') {
      _filteredGames = _games;
    } else {
      _filteredGames = _games.where((game) => game.sport == sport).toList();
    }
    notifyListeners();
  }

  void selectGame(GameModel game) {
    _selectedGame = game;
    notifyListeners();
  }

  void searchGames(String query) {
    if (query.isEmpty) {
      _filteredGames = _games;
    } else {
      _filteredGames = _games.where((game) {
        return game.title.toLowerCase().contains(query.toLowerCase()) ||
            game.sport.toLowerCase().contains(query.toLowerCase()) ||
            game.venueName.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }
    notifyListeners();
  }

  Future<bool> createGame({
    required String title,
    required String sport,
    required String description,
    required String venueId,
    required String venueName,
    required String venueAddress,
    required DateTime dateTime,
    required int duration,
    required int maxPlayers,
    required double pricePerPlayer,
    required String skillLevel,
    required String hostId,
    required String hostName,
    String? hostImage,
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    final game = GameModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      sport: sport,
      description: description,
      venueId: venueId,
      venueName: venueName,
      venueAddress: venueAddress,
      dateTime: dateTime,
      duration: duration,
      maxPlayers: maxPlayers,
      currentPlayers: 1,
      pricePerPlayer: pricePerPlayer,
      skillLevel: skillLevel,
      hostId: hostId,
      hostName: hostName,
      hostImage: hostImage,
      playerIds: [hostId],
      status: 'open',
      createdAt: DateTime.now(),
    );

    _games.insert(0, game);
    _myGames.add(game);

    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> joinGame(String gameId, String userId) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final index = _games.indexWhere((g) => g.id == gameId);
    if (index != -1) {
      final game = _games[index];
      if (!game.isFull && !game.playerIds.contains(userId)) {
        final updatedGame = GameModel(
          id: game.id,
          title: game.title,
          sport: game.sport,
          description: game.description,
          venueId: game.venueId,
          venueName: game.venueName,
          venueAddress: game.venueAddress,
          dateTime: game.dateTime,
          duration: game.duration,
          maxPlayers: game.maxPlayers,
          currentPlayers: game.currentPlayers + 1,
          pricePerPlayer: game.pricePerPlayer,
          skillLevel: game.skillLevel,
          hostId: game.hostId,
          hostName: game.hostName,
          hostImage: game.hostImage,
          playerIds: [...game.playerIds, userId],
          status: game.currentPlayers + 1 >= game.maxPlayers ? 'full' : 'open',
          createdAt: game.createdAt,
        );
        _games[index] = updatedGame;
        _myGames.add(updatedGame);
      }
    }

    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<void> leaveGame(String gameId, String userId) async {
    final index = _games.indexWhere((g) => g.id == gameId);
    if (index != -1) {
      final game = _games[index];
      if (game.playerIds.contains(userId) && game.hostId != userId) {
        final updatedPlayerIds = game.playerIds.where((id) => id != userId).toList();
        final updatedGame = GameModel(
          id: game.id,
          title: game.title,
          sport: game.sport,
          description: game.description,
          venueId: game.venueId,
          venueName: game.venueName,
          venueAddress: game.venueAddress,
          dateTime: game.dateTime,
          duration: game.duration,
          maxPlayers: game.maxPlayers,
          currentPlayers: game.currentPlayers - 1,
          pricePerPlayer: game.pricePerPlayer,
          skillLevel: game.skillLevel,
          hostId: game.hostId,
          hostName: game.hostName,
          hostImage: game.hostImage,
          playerIds: updatedPlayerIds,
          status: 'open',
          createdAt: game.createdAt,
        );
        _games[index] = updatedGame;
        _myGames.removeWhere((g) => g.id == gameId);
        notifyListeners();
      }
    }
  }

  List<GameModel> getUpcomingGames() {
    return _games.where((game) => game.dateTime.isAfter(DateTime.now())).toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  Future<void> cancelGame(String gameId) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final index = _games.indexWhere((g) => g.id == gameId);
    if (index != -1) {
      final game = _games[index];
      final updatedGame = GameModel(
        id: game.id,
        title: game.title,
        sport: game.sport,
        description: game.description,
        venueId: game.venueId,
        venueName: game.venueName,
        venueAddress: game.venueAddress,
        dateTime: game.dateTime,
        duration: game.duration,
        maxPlayers: game.maxPlayers,
        currentPlayers: game.currentPlayers,
        pricePerPlayer: game.pricePerPlayer,
        skillLevel: game.skillLevel,
        hostId: game.hostId,
        hostName: game.hostName,
        hostImage: game.hostImage,
        playerIds: game.playerIds,
        status: 'cancelled',
        createdAt: game.createdAt,
      );
      _games[index] = updatedGame;
      _myGames.removeWhere((g) => g.id == gameId);
    }

    _isLoading = false;
    notifyListeners();
  }
}
