import 'package:flutter/material.dart';
import '../models/venue_model.dart';
import '../services/mock_data_service.dart';

class VenueProvider extends ChangeNotifier {
  List<VenueModel> _venues = [];
  List<VenueModel> _filteredVenues = [];
  List<BookingModel> _bookings = [];
  VenueModel? _selectedVenue;
  bool _isLoading = false;
  String _selectedSport = 'All';
  String _selectedCity = 'All';

  List<VenueModel> get venues => _filteredVenues.isEmpty ? _venues : _filteredVenues;
  List<BookingModel> get bookings => _bookings;
  VenueModel? get selectedVenue => _selectedVenue;
  bool get isLoading => _isLoading;
  String get selectedSport => _selectedSport;
  String get selectedCity => _selectedCity;

  Future<void> loadVenues() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));
    _venues = MockDataService.getVenues();
    _filteredVenues = _venues;

    _isLoading = false;
    notifyListeners();
  }

  void filterBySport(String sport) {
    _selectedSport = sport;
    _applyFilters();
  }

  void filterByCity(String city) {
    _selectedCity = city;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredVenues = _venues.where((venue) {
      bool sportMatch = _selectedSport == 'All' || venue.sports.contains(_selectedSport);
      bool cityMatch = _selectedCity == 'All' || venue.city == _selectedCity;
      return sportMatch && cityMatch;
    }).toList();
    notifyListeners();
  }

  void selectVenue(VenueModel venue) {
    _selectedVenue = venue;
    notifyListeners();
  }

  void searchVenues(String query) {
    if (query.isEmpty) {
      _filteredVenues = _venues;
    } else {
      _filteredVenues = _venues.where((venue) {
        return venue.name.toLowerCase().contains(query.toLowerCase()) ||
            venue.address.toLowerCase().contains(query.toLowerCase()) ||
            venue.sports.any((sport) => sport.toLowerCase().contains(query.toLowerCase()));
      }).toList();
    }
    notifyListeners();
  }

  Future<bool> bookVenue({
    required String venueId,
    required String venueName,
    required String userId,
    required String sport,
    required DateTime date,
    required String timeSlot,
    required double amount,
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    final booking = BookingModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      venueId: venueId,
      venueName: venueName,
      userId: userId,
      sport: sport,
      date: date,
      timeSlot: timeSlot,
      amount: amount,
      status: 'confirmed',
      createdAt: DateTime.now(),
    );

    _bookings.add(booking);

    _isLoading = false;
    notifyListeners();
    return true;
  }

  void cancelBooking(String bookingId) {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      _bookings.removeAt(index);
      notifyListeners();
    }
  }
}
