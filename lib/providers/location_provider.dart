import 'package:flutter/material.dart';

class LocationProvider extends ChangeNotifier {
  String _selectedCity = 'Bangalore';
  String _selectedArea = 'All Areas';
  double _latitude = 12.9716;
  double _longitude = 77.5946;
  double _searchRadius = 10.0; // km

  // Available cities
  final List<String> cities = [
    'Bangalore',
    'Mumbai',
    'Delhi',
    'Chennai',
    'Hyderabad',
    'Pune',
    'Kolkata',
  ];

  // Areas per city
  final Map<String, List<String>> areas = {
    'Bangalore': ['All Areas', 'Koramangala', 'Indiranagar', 'HSR Layout', 'Whitefield', 'Marathahalli', 'JP Nagar', 'Jayanagar'],
    'Mumbai': ['All Areas', 'Andheri', 'Bandra', 'Powai', 'Thane', 'Malad', 'Goregaon'],
    'Delhi': ['All Areas', 'Connaught Place', 'Dwarka', 'Rohini', 'Saket', 'Vasant Kunj'],
    'Chennai': ['All Areas', 'T Nagar', 'Anna Nagar', 'Velachery', 'Adyar', 'OMR'],
    'Hyderabad': ['All Areas', 'Hitech City', 'Gachibowli', 'Banjara Hills', 'Jubilee Hills'],
    'Pune': ['All Areas', 'Koregaon Park', 'Hinjewadi', 'Kharadi', 'Viman Nagar'],
    'Kolkata': ['All Areas', 'Salt Lake', 'Park Street', 'New Town', 'Ballygunge'],
  };

  String get selectedCity => _selectedCity;
  String get selectedArea => _selectedArea;
  double get latitude => _latitude;
  double get longitude => _longitude;
  double get searchRadius => _searchRadius;
  List<String> get currentAreas => areas[_selectedCity] ?? ['All Areas'];

  void setCity(String city) {
    _selectedCity = city;
    _selectedArea = 'All Areas';
    _updateCoordinates();
    notifyListeners();
  }

  void setArea(String area) {
    _selectedArea = area;
    notifyListeners();
  }

  void setSearchRadius(double radius) {
    _searchRadius = radius;
    notifyListeners();
  }

  void _updateCoordinates() {
    // Mock coordinates for cities
    final cityCoords = {
      'Bangalore': {'lat': 12.9716, 'lng': 77.5946},
      'Mumbai': {'lat': 19.0760, 'lng': 72.8777},
      'Delhi': {'lat': 28.6139, 'lng': 77.2090},
      'Chennai': {'lat': 13.0827, 'lng': 80.2707},
      'Hyderabad': {'lat': 17.3850, 'lng': 78.4867},
      'Pune': {'lat': 18.5204, 'lng': 73.8567},
      'Kolkata': {'lat': 22.5726, 'lng': 88.3639},
    };
    
    final coords = cityCoords[_selectedCity];
    if (coords != null) {
      _latitude = coords['lat']!;
      _longitude = coords['lng']!;
    }
  }

  String get locationDisplay {
    if (_selectedArea == 'All Areas') {
      return _selectedCity;
    }
    return '$_selectedArea, $_selectedCity';
  }
}
