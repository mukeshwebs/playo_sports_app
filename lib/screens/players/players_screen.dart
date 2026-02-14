import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/player_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/location_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../utils/constants.dart' hide AppColors;
import '../../widgets/player_card.dart';

class PlayersScreen extends StatefulWidget {
  const PlayersScreen({super.key});

  @override
  State<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends State<PlayersScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Ensure players are loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
      if (playerProvider.allPlayers.isEmpty) {
        playerProvider.loadPlayers();
      }
    });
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
          '👤 Find Players',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Consumer<PlayerProvider>(
            builder: (context, provider, _) {
              final filterCount = provider.activeFilterCount;
              return Stack(
                children: [
                  IconButton(
                    onPressed: () => _showFilterBottomSheet(context),
                    icon: const Icon(Icons.tune, color: Colors.white),
                  ),
                  if (filterCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$filterCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar - same background as app
          Container(
            color: AppColors.background,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              onChanged: (value) {
                Provider.of<PlayerProvider>(context, listen: false).searchPlayers(value);
              },
              decoration: InputDecoration(
                hintText: 'Search by name, location, sport...',
                hintStyle: const TextStyle(color: AppColors.textSecondary),
                prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: AppColors.textSecondary),
                        onPressed: () {
                          _searchController.clear();
                          Provider.of<PlayerProvider>(context, listen: false).searchPlayers('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppColors.cardBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          
          // Location selector
          Consumer<LocationProvider>(
            builder: (context, locationProvider, _) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: AppColors.cardBackground,
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _showLocationPicker(context, locationProvider),
                        child: Row(
                          children: [
                            Text(
                              locationProvider.locationDisplay,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                            const Icon(Icons.keyboard_arrow_down, size: 20, color: Colors.white),
                          ],
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _showSortOptions(context),
                      icon: const Icon(Icons.sort, size: 18),
                      label: Consumer<PlayerProvider>(
                        builder: (context, provider, _) {
                          return Text(_getSortLabel(provider.sortBy));
                        },
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          
          // Sport Filter chips
          Consumer<PlayerProvider>(
            builder: (context, provider, _) {
              return Container(
                height: 50,
                color: AppColors.cardBackground,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: 1 + SportsList.sports.length,
                  itemBuilder: (context, index) {
                    final isAll = index == 0;
                    final sport = isAll ? null : SportsList.sports[index - 1];
                    final label = isAll ? 'All' : sport!['name'] as String;
                    
                    return _buildFilterChip(
                      label,
                      provider.selectedSport == label,
                    );
                  },
                ),
              );
            },
          ),
          
          const Divider(height: 1, color: AppColors.border),
          
          // Active filters display
          Consumer<PlayerProvider>(
            builder: (context, provider, _) {
              if (provider.activeFilterCount == 0) return const SizedBox.shrink();
              
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: AppColors.primary.withValues(alpha: 0.05),
                child: Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            if (provider.selectedSkillLevel != 'All')
                              _buildActiveFilterChip(
                                provider.selectedSkillLevel,
                                () => provider.filterBySkillLevel('All'),
                              ),
                            if (provider.selectedCity != 'All')
                              _buildActiveFilterChip(
                                provider.selectedCity,
                                () => provider.filterByCity('All'),
                              ),
                          ],
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => provider.clearFilters(),
                      child: const Text('Clear All'),
                    ),
                  ],
                ),
              );
            },
          ),
          
          // Results count
          Consumer<PlayerProvider>(
            builder: (context, provider, _) {
              final count = provider.players.length;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                alignment: Alignment.centerLeft,
                child: Text(
                  '$count player${count != 1 ? 's' : ''} found',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              );
            },
          ),
          
          // Players List
          Expanded(
            child: Consumer2<PlayerProvider, AuthProvider>(
              builder: (context, playerProvider, authProvider, _) {
                if (playerProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                final currentUserId = authProvider.currentUser?.id ?? '';
                final players = playerProvider.players
                    .where((p) => p.id != currentUserId)
                    .toList();

                if (players.isEmpty) {
                  return _buildEmptyState();
                }

                return RefreshIndicator(
                  onRefresh: () => playerProvider.loadPlayers(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: players.length,
                    itemBuilder: (context, index) {
                      final player = players[index];
                      final isConnected = playerProvider.isConnected(player.id);
                      final hasPending = playerProvider.hasPendingRequest(player.id);

                      return Padding(
                        key: ValueKey(player.id),
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PlayerCard(
                          player: player,
                          isConnected: isConnected,
                          hasPendingRequest: hasPending,
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              '/player-details',
                              arguments: player,
                            );
                          },
                          onConnect: () async {
                            final user = authProvider.currentUser!;
                            await playerProvider.sendConnectionRequest(
                              user.id,
                              user.name,
                              user.profileImage,
                              player.id,
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Connection request sent to ${player.name}'),
                                  backgroundColor: AppColors.success,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '👤',
            style: GoogleFonts.varelaRound(fontSize: 80),
          ),
          const SizedBox(height: 16),
          Text(
            'No players found',
            style: GoogleFonts.varelaRound(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your filters or search',
            style: GoogleFonts.varelaRound(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () {
              Provider.of<PlayerProvider>(context, listen: false).clearFilters();
              _searchController.clear();
            },
            icon: const Icon(Icons.refresh),
            label: Text(
              'Clear Filters',
              style: GoogleFonts.varelaRound(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return Padding(
      key: ValueKey(label),
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          Provider.of<PlayerProvider>(context, listen: false).filterBySport(label);
        },
        selectedColor: AppColors.primary,
        checkmarkColor: Colors.white,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.white,
          fontSize: 13,
        ),
        backgroundColor: AppColors.cardBackgroundLight,
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
    );
  }

  Widget _buildActiveFilterChip(String label, VoidCallback onRemove) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: Chip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        deleteIcon: const Icon(Icons.close, size: 16),
        onDeleted: onRemove,
        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
        deleteIconColor: AppColors.primary,
        labelStyle: const TextStyle(color: AppColors.primary),
        padding: EdgeInsets.zero,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  String _getSortLabel(String sortBy) {
    switch (sortBy) {
      case 'rating':
        return '⭐ Rating';
      case 'activity':
        return '🎮 Activity';
      case 'name':
        return 'Name (A-Z)';
      default:
        return '📍 Nearby';
    }
  }

  void _showLocationPicker(BuildContext context, LocationProvider locationProvider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '📍 Select Location',
                      style: GoogleFonts.varelaRound(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('🏙️ City', style: GoogleFonts.varelaRound(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.white)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: locationProvider.cities.map((city) {
                    final isSelected = city == locationProvider.selectedCity;
                    return ChoiceChip(
                      key: ValueKey('city_$city'),
                      label: Text(city),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          locationProvider.setCity(city);
                          Provider.of<PlayerProvider>(context, listen: false).filterByCity(city);
                        }
                      },
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.cardBackgroundLight,
                      side: const BorderSide(color: AppColors.border),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.white,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                Text('📍 Area', style: GoogleFonts.varelaRound(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.white)),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: locationProvider.currentAreas.asMap().entries.map((entry) {
                          final area = entry.value;
                          final isSelected = area == locationProvider.selectedArea;
                          return ChoiceChip(
                            key: ValueKey(area),
                            label: Text(area),
                            selected: isSelected,
                            onSelected: (selected) {
                              if (selected) {
                                locationProvider.setArea(area);
                                Provider.of<PlayerProvider>(context, listen: false)
                                    .filterByArea(area == 'All Areas' ? 'All' : area);
                                Navigator.pop(context);
                              }
                            },
                            selectedColor: AppColors.primary,
                            backgroundColor: AppColors.cardBackgroundLight,
                            side: const BorderSide(color: AppColors.border),
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : Colors.white,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showSortOptions(BuildContext context) {
    final provider = Provider.of<PlayerProvider>(context, listen: false);
    
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '🔀 Sort By',
              style: GoogleFonts.varelaRound(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            _buildSortOption('distance', '📍 Nearby', Icons.near_me, provider),
            _buildSortOption('rating', '⭐ Highest Rating', Icons.star, provider),
            _buildSortOption('activity', '🎮 Most Active', Icons.trending_up, provider),
            _buildSortOption('name', 'Name (A-Z)', Icons.sort_by_alpha, provider),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildSortOption(String value, String label, IconData icon, PlayerProvider provider) {
    final isSelected = provider.sortBy == value;
    return ListTile(
      leading: Icon(icon, color: isSelected ? AppColors.primary : AppColors.textSecondary),
      title: Text(
        label,
        style: GoogleFonts.varelaRound(
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          color: isSelected ? AppColors.primary : Colors.white,
        ),
      ),
      trailing: isSelected ? const Icon(Icons.check, color: AppColors.primary) : null,
      onTap: () {
        provider.setSortBy(value);
        Navigator.pop(context);
      },
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Consumer<PlayerProvider>(
          builder: (context, provider, _) {
            return DraggableScrollableSheet(
              initialChildSize: 0.7,
              minChildSize: 0.5,
              maxChildSize: 0.9,
              expand: false,
              builder: (context, scrollController) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '🎛️ Filters',
                            style: GoogleFonts.varelaRound(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              provider.clearFilters();
                            },
                            child: const Text('Reset All'),
                          ),
                        ],
                      ),
                      const Divider(color: AppColors.border),
                      Expanded(
                        child: ListView(
                          controller: scrollController,
                          children: [
                            // Skill Level
                            Text(
                              '🏆 Skill Level',
                              style: GoogleFonts.varelaRound(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.white),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: ['All', ...SkillLevels.levels].map((level) {
                                final isSelected = provider.selectedSkillLevel == level;
                                return ChoiceChip(
                                  key: ValueKey('skill_$level'),
                                  label: Text(level),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    provider.filterBySkillLevel(level);
                                  },
                                  selectedColor: AppColors.primary,
                                  backgroundColor: AppColors.cardBackgroundLight,
                                  side: const BorderSide(color: AppColors.border),
                                  labelStyle: TextStyle(
                                    color: isSelected ? Colors.white : Colors.white,
                                  ),
                                );
                              }).toList(),
                            ),
                            
                            const SizedBox(height: 24),
                            
                            // Distance
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '📍 Max Distance',
                                  style: GoogleFonts.varelaRound(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.white),
                                ),
                                Text(
                                  '${provider.maxDistance.round()} km',
                                  style: GoogleFonts.varelaRound(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Slider(
                              value: provider.maxDistance,
                              min: 1,
                              max: 100,
                              divisions: 99,
                              activeColor: AppColors.primary,
                              inactiveColor: AppColors.border,
                              onChanged: (value) {
                                provider.setMaxDistance(value);
                              },
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // Sport (duplicated for filter sheet)
                            Text(
                              '🏆 Sport',
                              style: GoogleFonts.varelaRound(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.white),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                ChoiceChip(
                                  key: const ValueKey('sport_all'),
                                  label: const Text('All'),
                                  selected: provider.selectedSport == 'All',
                                  onSelected: (selected) => provider.filterBySport('All'),
                                  selectedColor: AppColors.primary,
                                  backgroundColor: AppColors.cardBackgroundLight,
                                  side: const BorderSide(color: AppColors.border),
                                  labelStyle: TextStyle(
                                    color: provider.selectedSport == 'All' ? Colors.white : Colors.white,
                                  ),
                                ),
                                ...SportsList.sports.map((sport) {
                                  final name = sport['name'] as String;
                                  final icon = sport['icon'] as IconData;
                                  final isSelected = provider.selectedSport == name;
                                  return ChoiceChip(
                                    key: ValueKey('sport_$name'),
                                    avatar: Icon(
                                      icon,
                                      size: 18,
                                      color: isSelected ? Colors.white : AppColors.primary,
                                    ),
                                    label: Text(name),
                                    selected: isSelected,
                                    onSelected: (selected) => provider.filterBySport(name),
                                    selectedColor: AppColors.primary,
                                    backgroundColor: AppColors.cardBackgroundLight,
                                    side: const BorderSide(color: AppColors.border),
                                    labelStyle: TextStyle(
                                      color: isSelected ? Colors.white : Colors.white,
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            '👤 Show ${provider.players.length} Players',
                            style: GoogleFonts.varelaRound(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
