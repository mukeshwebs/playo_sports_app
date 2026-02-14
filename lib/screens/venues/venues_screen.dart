import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/venue_provider.dart';
import '../../utils/constants.dart' hide AppColors;
import '../../widgets/venue_card.dart';

class VenuesScreen extends StatefulWidget {
  const VenuesScreen({super.key});

  @override
  State<VenuesScreen> createState() => _VenuesScreenState();
}

class _VenuesScreenState extends State<VenuesScreen> {
  String _selectedSport = 'All';
  final _searchController = TextEditingController();
  
  // Cache sport filter list for ListView.builder
  late final List<String> _sportFilterList;
  
  @override
  void initState() {
    super.initState();
    _sportFilterList = ['All', ...SportsList.sports.map((sport) => sport['name'] as String)];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          '🏟️ Book Venues',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: () => _showFilterBottomSheet(),
            icon: const Icon(Icons.filter_list, color: Colors.white),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search
          RepaintBoundary(
            child: Container(
              color: AppColors.background,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                onChanged: (value) {
                  Provider.of<VenueProvider>(context, listen: false).searchVenues(value);
                },
                decoration: InputDecoration(
                  hintText: 'Search venues...',
                  hintStyle: const TextStyle(color: AppColors.textSecondary),
                  prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                  filled: true,
                  fillColor: AppColors.cardBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          // Sport Filter - Using ListView.builder for better performance
          RepaintBoundary(
            child: Container(
              height: 50,
              color: AppColors.cardBackground,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _sportFilterList.length,
                itemBuilder: (context, index) {
                  return _buildFilterChip(
                    _sportFilterList[index],
                    key: ValueKey<String>('sport_filter_${_sportFilterList[index]}'),
                  );
                },
              ),
            ),
          ),
          // Venues List
          Expanded(
            child: Consumer<VenueProvider>(
              builder: (context, venueProvider, _) {
                if (venueProvider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                final venues = venueProvider.venues;

                if (venues.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('📍', style: TextStyle(fontSize: 64)),
                        const SizedBox(height: 16),
                        Text(
                          'No venues found',
                          style: GoogleFonts.varelaRound(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: venues.length,
                  itemBuilder: (context, index) {
                    final venue = venues[index];
                    return RepaintBoundary(
                      child: Padding(
                        key: ValueKey<String>('venue_${venue.id}'),
                        padding: const EdgeInsets.only(bottom: 16),
                        child: VenueCard(
                          venue: venue,
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              '/venue-details',
                              arguments: venue,
                            );
                          },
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
    );
  }

  Widget _buildFilterChip(String sport, {Key? key}) {
    final isSelected = _selectedSport == sport;
    return Padding(
      key: key,
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(sport, style: GoogleFonts.varelaRound()),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => _selectedSport = sport);
          Provider.of<VenueProvider>(context, listen: false).filterBySport(sport);
        },
        selectedColor: AppColors.primary,
        checkmarkColor: Colors.white,
        labelStyle: const TextStyle(
          color: Colors.white,
        ),
        backgroundColor: AppColors.cardBackground,
        side: const BorderSide(color: AppColors.border),
      ),
    );
  }

  void _showFilterBottomSheet() {
    String priceFilter = 'Any';
    String ratingFilter = 'Any';
    List<String> selectedAmenities = [];
    
    final amenities = ['Parking', 'Changing Room', 'Floodlights', 'Drinking Water', 'Washroom', 'Cafeteria'];
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) => SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  '🎯 Filter Venues',
                  style: GoogleFonts.varelaRound(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                
                // Price Range
                Text(
                  '💰 Price Range',
                  style: GoogleFonts.varelaRound(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: ['Any', '₹0-500', '₹500-1000', '₹1000+'].map((price) {
                    final isSelected = priceFilter == price;
                    return ChoiceChip(
                      key: ValueKey<String>('price_$price'),
                      label: Text(price, style: GoogleFonts.varelaRound()),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.cardBackground,
                      side: const BorderSide(color: AppColors.border),
                      labelStyle: const TextStyle(
                        color: Colors.white,
                      ),
                      onSelected: (_) => setModalState(() => priceFilter = price),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                
                // Rating
                Text(
                  '⭐ Minimum Rating',
                  style: GoogleFonts.varelaRound(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: ['Any', '3+', '4+', '4.5+'].map((rating) {
                    final isSelected = ratingFilter == rating;
                    return ChoiceChip(
                      key: ValueKey<String>('rating_$rating'),
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (rating != 'Any') const Text('⭐', style: TextStyle(fontSize: 12)),
                          const SizedBox(width: 4),
                          Text(rating, style: GoogleFonts.varelaRound()),
                        ],
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.cardBackground,
                      side: const BorderSide(color: AppColors.border),
                      labelStyle: const TextStyle(
                        color: Colors.white,
                      ),
                      onSelected: (_) => setModalState(() => ratingFilter = rating),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                
                // Amenities
                Text(
                  '🎯 Amenities',
                  style: GoogleFonts.varelaRound(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: amenities.map((amenity) {
                    final isSelected = selectedAmenities.contains(amenity);
                    return FilterChip(
                      key: ValueKey<String>('amenity_$amenity'),
                      label: Text(amenity, style: GoogleFonts.varelaRound()),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.cardBackground,
                      side: const BorderSide(color: AppColors.border),
                      checkmarkColor: Colors.white,
                      labelStyle: const TextStyle(
                        color: Colors.white,
                      ),
                      onSelected: (selected) {
                        setModalState(() {
                          if (selected) {
                            selectedAmenities.add(amenity);
                          } else {
                            selectedAmenities.remove(amenity);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                
                // Apply button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Filters applied'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Apply Filters',
                      style: GoogleFonts.varelaRound(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      setModalState(() {
                        priceFilter = 'Any';
                        ratingFilter = 'Any';
                        selectedAmenities.clear();
                      });
                    },
                    child: Text('Reset Filters', style: GoogleFonts.varelaRound(color: AppColors.textSecondary)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
