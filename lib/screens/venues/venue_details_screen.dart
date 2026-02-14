import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../models/venue_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/venue_provider.dart';

class VenueDetailsScreen extends StatefulWidget {
  const VenueDetailsScreen({super.key});

  @override
  State<VenueDetailsScreen> createState() => _VenueDetailsScreenState();
}

class _VenueDetailsScreenState extends State<VenueDetailsScreen> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedSlot;
  String _selectedSport = '';
  bool _isFavorite = false;
  
  // Cache for time slots
  static const List<String> _timeSlots = [
    '06:00 AM', '07:00 AM', '08:00 AM', '09:00 AM',
    '05:00 PM', '06:00 PM', '07:00 PM', '08:00 PM',
  ];
  
  static const List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final venue = ModalRoute.of(context)?.settings.arguments as VenueModel;

    if (_selectedSport.isEmpty && venue.sports.isNotEmpty) {
      _selectedSport = venue.sports.first;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // App Bar with Image
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: Colors.transparent,
            iconTheme: const IconThemeData(color: Colors.white),
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white),
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => _shareVenue(venue),
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.share, color: Colors.white),
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() => _isFavorite = !_isFavorite);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(_isFavorite ? 'Added to favorites' : 'Removed from favorites'),
                      backgroundColor: _isFavorite ? AppColors.success : AppColors.textSecondary,
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: _isFavorite ? Colors.red : Colors.white,
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: RepaintBoundary(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    venue.images.isNotEmpty
                        ? Image.network(
                            venue.images.first,
                            fit: BoxFit.cover,
                            cacheHeight: 500,
                            cacheWidth: 800,
                            errorBuilder: (context, error, stackTrace) => Container(
                              color: AppColors.primary,
                              child: const Icon(Icons.sports, size: 64, color: Colors.white54),
                            ),
                          )
                        : Container(
                            color: AppColors.primary,
                            child: const Icon(Icons.sports, size: 64, color: Colors.white54),
                          ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.7),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 16,
                      left: 16,
                      right: 16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (venue.isVerified)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.verified, color: Colors.white, size: 14),
                                  const SizedBox(width: 4),
                                  Text('Verified', style: GoogleFonts.varelaRound(color: Colors.white, fontSize: 12)),
                                ],
                              ),
                            ),
                          const SizedBox(height: 8),
                          Text(
                            '🏟️ ${venue.name}',
                            style: GoogleFonts.varelaRound(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Row(
                            children: [
                              const Text('⭐', style: TextStyle(fontSize: 16)),
                              const SizedBox(width: 4),
                              Text(
                                '${venue.rating} (${venue.reviewCount} reviews)',
                                style: GoogleFonts.varelaRound(color: Colors.white70),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Location & Contact
                RepaintBoundary(
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        _buildInfoRow(
                          '📍',
                          venue.address,
                          'View on Map',
                          () => _openMap(venue),
                        ),
                        const Divider(color: AppColors.border),
                        _buildInfoRow(
                          '⏰',
                          '${venue.openTime} - ${venue.closeTime}',
                          null,
                          null,
                        ),
                        const Divider(color: AppColors.border),
                        _buildInfoRow(
                          '📞',
                          venue.contactPhone,
                          'Call',
                          () => _callVenue(venue.contactPhone),
                        ),
                      ],
                    ),
                  ),
                ),

                // Sports Available
                RepaintBoundary(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('⚽ Sports Available',
                          style: GoogleFonts.varelaRound(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: venue.sports.asMap().entries.map((entry) {
                            final sport = entry.value;
                            final isSelected = _selectedSport == sport;
                            return GestureDetector(
                              key: ValueKey<String>('sport_${entry.key}_$sport'),
                              onTap: () => setState(() => _selectedSport = sport),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.primary : AppColors.cardBackground,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected ? AppColors.primary : AppColors.border,
                                  ),
                                ),
                                child: Text(
                                  sport,
                                  style: GoogleFonts.varelaRound(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Select Date
                RepaintBoundary(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('📅 Select Date',
                          style: GoogleFonts.varelaRound(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 80,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: 7,
                            itemBuilder: (context, index) {
                              final date = DateTime.now().add(Duration(days: index));
                              final isSelected = _selectedDate.day == date.day;
                              return GestureDetector(
                                key: ValueKey<String>('date_${date.day}_${date.month}'),
                                onTap: () => setState(() => _selectedDate = date),
                                child: Container(
                                  width: 60,
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.primary : AppColors.cardBackground,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected ? AppColors.primary : AppColors.border,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        _days[date.weekday - 1],
                                        style: GoogleFonts.varelaRound(
                                          color: isSelected ? Colors.white70 : AppColors.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${date.day}',
                                        style: GoogleFonts.varelaRound(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Available Slots
                RepaintBoundary(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('🎯 Available Slots',
                          style: GoogleFonts.varelaRound(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _timeSlots.asMap().entries.map((entry) {
                            final slot = entry.value;
                            final isSelected = _selectedSlot == slot;
                            return GestureDetector(
                              key: ValueKey<String>('slot_${entry.key}_$slot'),
                              onTap: () => setState(() => _selectedSlot = slot),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.primary : AppColors.cardBackground,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isSelected ? AppColors.primary : AppColors.border,
                                  ),
                                ),
                                child: Text(
                                  slot,
                                  style: GoogleFonts.varelaRound(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Amenities
                RepaintBoundary(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('🎯 Amenities',
                          style: GoogleFonts.varelaRound(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: venue.amenities.asMap().entries.map((entry) {
                            final amenity = entry.value;
                            return Row(
                              key: ValueKey<String>('amenity_${entry.key}_$amenity'),
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(_getAmenityIcon(amenity), size: 18, color: AppColors.primary),
                                const SizedBox(width: 4),
                                Text(amenity, style: GoogleFonts.varelaRound(color: AppColors.textSecondary)),
                              ],
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          border: Border(top: BorderSide(color: AppColors.border)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('💰 Price', style: GoogleFonts.varelaRound(color: AppColors.textSecondary, fontSize: 12)),
                  Text(
                    '₹${venue.pricePerHour.toInt()}/hour',
                    style: GoogleFonts.varelaRound(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 24),
              Expanded(
                child: ElevatedButton(
                  onPressed: _selectedSlot == null
                      ? null
                      : () => _handleBooking(context, venue),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Book Now',
                    style: GoogleFonts.varelaRound(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String emoji, String text, String? action, VoidCallback? onAction) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: GoogleFonts.varelaRound(color: Colors.white))),
          if (action != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(action, style: GoogleFonts.varelaRound(color: AppColors.primary)),
            ),
        ],
      ),
    );
  }

  IconData _getAmenityIcon(String amenity) {
    final icons = {
      'Parking': Icons.local_parking,
      'Changing Rooms': Icons.checkroom,
      'Cafeteria': Icons.restaurant,
      'WiFi': Icons.wifi,
      'First Aid': Icons.medical_services,
      'Floodlights': Icons.light,
      'Equipment Rental': Icons.sports,
      'Air Conditioning': Icons.ac_unit,
      'Coaching': Icons.school,
      'Shower': Icons.shower,
      'Locker': Icons.lock,
    };
    return icons[amenity] ?? Icons.check_circle;
  }

  void _handleBooking(BuildContext context, VenueModel venue) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final venueProvider = Provider.of<VenueProvider>(context, listen: false);

    final success = await venueProvider.bookVenue(
      venueId: venue.id,
      venueName: venue.name,
      userId: authProvider.currentUser?.id ?? '',
      sport: _selectedSport,
      date: _selectedDate,
      timeSlot: _selectedSlot!,
      amount: venue.pricePerHour,
    );

    if (success && context.mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.cardBackground,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: AppColors.success, size: 64),
              const SizedBox(height: 16),
              Text('✅ Booking Confirmed!',
                style: GoogleFonts.varelaRound(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text('${venue.name}\n$_selectedSlot on ${_selectedDate.day}/${_selectedDate.month}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.varelaRound(color: AppColors.textSecondary)
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Done'),
            ),
          ],
        ),
      );
    }
  }

  void _shareVenue(VenueModel venue) {
    final shareText = '''
🏟️ Check out ${venue.name}!

📍 ${venue.address}
⭐ ${venue.rating.toStringAsFixed(1)} rating
�� ₹${venue.pricePerHour.toInt()}/hour
⚽ Sports: ${venue.sports.join(', ')}

Book now on Playo: https://playo.app/venue/${venue.id}
''';
    
    Clipboard.setData(ClipboardData(text: shareText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Venue details copied to clipboard!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _openMap(VenueModel venue) async {
    // Try to open Google Maps with the address
    final query = Uri.encodeComponent(venue.address);
    final googleMapsUrl = 'https://www.google.com/maps/search/?api=1&query=$query';
    
    try {
      final uri = Uri.parse(googleMapsUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open maps')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        // Fallback: copy address to clipboard
        Clipboard.setData(ClipboardData(text: venue.address));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Address copied to clipboard'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  void _callVenue(String phone) async {
    final phoneUrl = 'tel:$phone';
    try {
      final uri = Uri.parse(phoneUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        if (mounted) {
          Clipboard.setData(ClipboardData(text: phone));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Phone number copied to clipboard'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Clipboard.setData(ClipboardData(text: phone));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Phone number copied to clipboard'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }
}
