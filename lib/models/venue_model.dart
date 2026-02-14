class VenueModel {
  final String id;
  final String name;
  final String description;
  final String address;
  final String city;
  final double latitude;
  final double longitude;
  final List<String> images;
  final List<String> sports;
  final List<String> amenities;
  final double rating;
  final int reviewCount;
  final double pricePerHour;
  final String openTime;
  final String closeTime;
  final bool isVerified;
  final String contactPhone;
  final Map<String, List<String>> availableSlots;
  // New fields for crowdsourced venue strategy
  final int usageCount;           // For popularity sorting
  final String? submittedBy;      // User who submitted the venue
  final bool isUserSubmitted;     // Whether this is user-submitted
  final Map<String, int>? ratingBreakdown; // 5: 45, 4: 30, etc.

  VenueModel({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.images,
    required this.sports,
    required this.amenities,
    required this.rating,
    required this.reviewCount,
    required this.pricePerHour,
    required this.openTime,
    required this.closeTime,
    this.isVerified = false,
    required this.contactPhone,
    required this.availableSlots,
    this.usageCount = 0,
    this.submittedBy,
    this.isUserSubmitted = false,
    this.ratingBreakdown,
  });

  factory VenueModel.fromJson(Map<String, dynamic> json) {
    return VenueModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      address: json['address'],
      city: json['city'],
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      images: List<String>.from(json['images'] ?? []),
      sports: List<String>.from(json['sports'] ?? []),
      amenities: List<String>.from(json['amenities'] ?? []),
      rating: json['rating'].toDouble(),
      reviewCount: json['reviewCount'],
      pricePerHour: json['pricePerHour'].toDouble(),
      openTime: json['openTime'],
      closeTime: json['closeTime'],
      isVerified: json['isVerified'] ?? false,
      contactPhone: json['contactPhone'],
      availableSlots: Map<String, List<String>>.from(
        json['availableSlots']?.map((key, value) => MapEntry(key, List<String>.from(value))) ?? {},
      ),
      usageCount: json['usageCount'] ?? 0,
      submittedBy: json['submittedBy'],
      isUserSubmitted: json['isUserSubmitted'] ?? false,
      ratingBreakdown: json['ratingBreakdown'] != null 
          ? Map<String, int>.from(json['ratingBreakdown'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'address': address,
      'city': city,
      'latitude': latitude,
      'longitude': longitude,
      'images': images,
      'sports': sports,
      'amenities': amenities,
      'rating': rating,
      'reviewCount': reviewCount,
      'pricePerHour': pricePerHour,
      'openTime': openTime,
      'closeTime': closeTime,
      'isVerified': isVerified,
      'contactPhone': contactPhone,
      'availableSlots': availableSlots,
      'usageCount': usageCount,
      'submittedBy': submittedBy,
      'isUserSubmitted': isUserSubmitted,
      'ratingBreakdown': ratingBreakdown,
    };
  }

  // Create a simple venue from manual input
  factory VenueModel.manual({
    required String name,
    required String address,
    String? city,
    double? latitude,
    double? longitude,
    String? submittedBy,
    List<String>? sports,
  }) {
    return VenueModel(
      id: 'manual_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      description: '',
      address: address,
      city: city ?? '',
      latitude: latitude ?? 0,
      longitude: longitude ?? 0,
      images: [],
      sports: sports ?? [],
      amenities: [],
      rating: 0,
      reviewCount: 0,
      pricePerHour: 0,
      openTime: '',
      closeTime: '',
      contactPhone: '',
      availableSlots: {},
      usageCount: 1,
      submittedBy: submittedBy,
      isUserSubmitted: true,
    );
  }
}

class BookingModel {
  final String id;
  final String venueId;
  final String venueName;
  final String userId;
  final String sport;
  final DateTime date;
  final String timeSlot;
  final double amount;
  final String status; // pending, confirmed, cancelled, completed
  final DateTime createdAt;

  BookingModel({
    required this.id,
    required this.venueId,
    required this.venueName,
    required this.userId,
    required this.sport,
    required this.date,
    required this.timeSlot,
    required this.amount,
    required this.status,
    required this.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'],
      venueId: json['venueId'],
      venueName: json['venueName'],
      userId: json['userId'],
      sport: json['sport'],
      date: DateTime.parse(json['date']),
      timeSlot: json['timeSlot'],
      amount: json['amount'].toDouble(),
      status: json['status'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'venueId': venueId,
      'venueName': venueName,
      'userId': userId,
      'sport': sport,
      'date': date.toIso8601String(),
      'timeSlot': timeSlot,
      'amount': amount,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
