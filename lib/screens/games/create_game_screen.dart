import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/venue_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../utils/constants.dart' hide AppColors;
import '../../models/venue_model.dart';
import '../../models/buddy_post_model.dart';

class CreateGameScreen extends StatefulWidget {
  const CreateGameScreen({super.key});

  @override
  State<CreateGameScreen> createState() => _CreateGameScreenState();
}

class _CreateGameScreenState extends State<CreateGameScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _maxPlayersController = TextEditingController();
  final _venueNameController = TextEditingController();
  final _venueAddressController = TextEditingController();

  String _selectedSport = 'Badminton';
  String _selectedSkillLevel = 'All Levels';
  VenueModel? _selectedVenue;
  bool _isManualVenue = false;
  GenderPreference _genderPreference = GenderPreference.all;
  bool _isFreeGame = true;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 18, minute: 0);
  int _duration = 60;
  int _currentStep = 0;

  final List<String> _skillLevels = ['All Levels', 'Beginner', 'Intermediate', 'Advanced', 'Professional'];
  final List<int> _durations = [30, 60, 90, 120, 180];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _maxPlayersController.dispose();
    _venueNameController.dispose();
    _venueAddressController.dispose();
    super.dispose();
  }

  String _getSportEmoji(String sport) {
    switch (sport.toLowerCase()) {
      case 'cricket': return '🏏';
      case 'badminton': return '🏸';
      case 'football': return '⚽';
      case 'basketball': return '🏀';
      case 'tennis': return '🎾';
      case 'swimming': return '🏊';
      case 'volleyball': return '🏐';
      default: return '🎮';
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.primary,
              surface: AppColors.cardBackground,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.primary,
              surface: AppColors.cardBackground,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  void _handleCreateGame() async {
    if (_formKey.currentState!.validate()) {
      // Validate venue
      if (_selectedVenue == null && !_isManualVenue) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please select or enter a venue', style: GoogleFonts.varelaRound()),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      if (_isManualVenue && _venueNameController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please enter venue name', style: GoogleFonts.varelaRound()),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final gameProvider = Provider.of<GameProvider>(context, listen: false);
      final user = authProvider.currentUser!;

      // Create manual venue if needed
      String venueId, venueName, venueAddress;
      if (_isManualVenue) {
        final manualVenue = VenueModel.manual(
          name: _venueNameController.text,
          address: _venueAddressController.text,
          submittedBy: user.id,
          sports: [_selectedSport],
        );
        venueId = manualVenue.id;
        venueName = manualVenue.name;
        venueAddress = manualVenue.address;
      } else {
        venueId = _selectedVenue!.id;
        venueName = _selectedVenue!.name;
        venueAddress = _selectedVenue!.address;
      }

      final dateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final success = await gameProvider.createGame(
        title: _titleController.text,
        sport: _selectedSport,
        description: _descriptionController.text,
        venueId: venueId,
        venueName: venueName,
        venueAddress: venueAddress,
        dateTime: dateTime,
        duration: _duration,
        maxPlayers: int.parse(_maxPlayersController.text),
        pricePerPlayer: double.parse(_priceController.text),
        skillLevel: _selectedSkillLevel,
        hostId: user.id,
        hostName: user.name,
        hostImage: user.profileImage,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🎮 Game created successfully!', style: GoogleFonts.varelaRound()),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          '🎮 Create Game',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close, color: Colors.white),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Step indicator
            _buildStepIndicator(),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _currentStep == 0
                    ? _buildStep1SportAndTitle()
                    : _currentStep == 1
                        ? _buildStep2Venue()
                        : _buildStep3DateTime(),
              ),
            ),
            // Bottom buttons
            _buildBottomButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    final steps = ['Sport', 'Venue', 'Details'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: List.generate(steps.length, (index) {
          final isActive = index == _currentStep;
          final isCompleted = index < _currentStep;
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isActive || isCompleted
                              ? AppColors.primary
                              : AppColors.cardBackground,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isActive ? AppColors.primary : AppColors.border,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: isCompleted
                              ? const Icon(Icons.check, color: Colors.black, size: 18)
                              : Text(
                                  '${index + 1}',
                                  style: GoogleFonts.varelaRound(
                                    color: isActive ? Colors.black : AppColors.textSecondary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        steps[index],
                        style: GoogleFonts.varelaRound(
                          color: isActive ? AppColors.primary : AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (index < steps.length - 1)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 20),
                      color: isCompleted ? AppColors.primary : AppColors.border,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStep1SportAndTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'What sport are you playing?',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        // Sport grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 1,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: SportsList.sports.length,
          itemBuilder: (context, index) {
            final sport = SportsList.sports[index]['name'] as String;
            final isSelected = _selectedSport == sport;
            return GestureDetector(
              onTap: () => setState(() => _selectedSport = sport),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.15)
                      : AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _getSportEmoji(sport),
                      style: const TextStyle(fontSize: 32),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      sport,
                      style: GoogleFonts.varelaRound(
                        color: isSelected ? AppColors.primary : Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        // Title
        Text(
          'Game Title',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _titleController,
          style: GoogleFonts.varelaRound(color: Colors.white),
          decoration: _inputDecoration(
            hint: 'e.g., Sunday ${_selectedSport} Match',
            prefix: '🏆 ',
          ),
          validator: (v) => v?.isEmpty == true ? 'Please enter a title' : null,
        ),
        const SizedBox(height: 16),
        // Skill level
        Text(
          'Skill Level',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _skillLevels.map((level) {
            final isSelected = _selectedSkillLevel == level;
            return GestureDetector(
              onTap: () => setState(() => _selectedSkillLevel = level),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
                ),
                child: Text(
                  level,
                  style: GoogleFonts.varelaRound(
                    color: isSelected ? Colors.black : Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStep2Venue() {
    final venueProvider = Provider.of<VenueProvider>(context);
    final popularVenues = venueProvider.venues.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Where are you playing?',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Select from popular venues or enter manually',
          style: GoogleFonts.varelaRound(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 20),

        // Toggle between popular and manual
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _isManualVenue = false),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: !_isManualVenue ? AppColors.primary : AppColors.cardBackground,
                    borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
                    border: Border.all(color: !_isManualVenue ? AppColors.primary : AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.star_rounded,
                        color: !_isManualVenue ? Colors.black : AppColors.textSecondary,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Popular',
                        style: GoogleFonts.varelaRound(
                          color: !_isManualVenue ? Colors.black : AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _isManualVenue = true),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: _isManualVenue ? AppColors.primary : AppColors.cardBackground,
                    borderRadius: const BorderRadius.horizontal(right: Radius.circular(12)),
                    border: Border.all(color: _isManualVenue ? AppColors.primary : AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.edit_location_alt,
                        color: _isManualVenue ? Colors.black : AppColors.textSecondary,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Manual',
                        style: GoogleFonts.varelaRound(
                          color: _isManualVenue ? Colors.black : AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        if (!_isManualVenue) ...[
          // Popular venues list
          if (popularVenues.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Icon(Icons.location_off, color: AppColors.textSecondary, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'No popular venues yet',
                    style: GoogleFonts.varelaRound(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Switch to manual entry',
                    style: GoogleFonts.varelaRound(color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            )
          else
            ...popularVenues.map((venue) => _buildVenueOption(venue)),
        ] else ...[
          // Manual venue entry
          Text(
            '📍 Venue Name',
            style: GoogleFonts.varelaRound(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _venueNameController,
            style: GoogleFonts.varelaRound(color: Colors.white),
            decoration: _inputDecoration(hint: 'e.g., City Sports Complex'),
          ),
          const SizedBox(height: 16),
          Text(
            '🗺️ Address',
            style: GoogleFonts.varelaRound(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _venueAddressController,
            style: GoogleFonts.varelaRound(color: Colors.white),
            maxLines: 2,
            decoration: _inputDecoration(hint: 'Enter full address...'),
          ),
          const SizedBox(height: 16),
          // Info box
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.primary, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Your venue will be saved for future games and shown to other players nearby.',
                    style: GoogleFonts.varelaRound(
                      color: AppColors.primary,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildVenueOption(VenueModel venue) {
    final isSelected = _selectedVenue?.id == venue.id;
    return GestureDetector(
      onTap: () => setState(() => _selectedVenue = venue),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text('🏟️', style: const TextStyle(fontSize: 24)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          venue.name,
                          style: GoogleFonts.varelaRound(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (venue.isVerified)
                        Icon(Icons.verified, color: AppColors.primary, size: 16),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    venue.address,
                    style: GoogleFonts.varelaRound(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (venue.rating > 0) ...[
                        Icon(Icons.star, color: Colors.amber, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          venue.rating.toStringAsFixed(1),
                          style: GoogleFonts.varelaRound(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Text(
                        '${venue.usageCount} games played',
                        style: GoogleFonts.varelaRound(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Radio<String>(
              value: venue.id,
              groupValue: _selectedVenue?.id,
              onChanged: (_) => setState(() => _selectedVenue = venue),
              activeColor: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep3DateTime() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'When is the game?',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        // Date and Time cards
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: _selectDate,
                child: _buildDateTimeCard(
                  icon: '📅',
                  label: 'Date',
                  value: '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: _selectTime,
                child: _buildDateTimeCard(
                  icon: '⏰',
                  label: 'Time',
                  value: _selectedTime.format(context),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        // Duration
        Text(
          'Duration',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _durations.map((d) {
            final isSelected = _duration == d;
            return GestureDetector(
              onTap: () => setState(() => _duration = d),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
                ),
                child: Text(
                  d >= 60 ? '${d ~/ 60}h ${d % 60 > 0 ? "${d % 60}m" : ""}' : '${d}m',
                  style: GoogleFonts.varelaRound(
                    color: isSelected ? Colors.black : Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        // Players and price
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '👥 Max Players',
                    style: GoogleFonts.varelaRound(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _maxPlayersController,
                    style: GoogleFonts.varelaRound(color: Colors.white),
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration(hint: 'e.g., 10'),
                    validator: (v) => v?.isEmpty == true ? 'Required' : null,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '💰 Price/Player',
                    style: GoogleFonts.varelaRound(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _priceController,
                    style: GoogleFonts.varelaRound(color: Colors.white),
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration(hint: '₹ 0 = Free'),
                    validator: (v) => v?.isEmpty == true ? 'Required' : null,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        // Description
        Text(
          '📝 Description (optional)',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _descriptionController,
          style: GoogleFonts.varelaRound(color: Colors.white),
          maxLines: 3,
          decoration: _inputDecoration(hint: 'Any rules or info players should know...'),
        ),
        const SizedBox(height: 24),
        // Gender Preference
        Text(
          '🎯 Who Can Join?',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: GenderPreference.values.map((pref) {
            final isSelected = _genderPreference == pref;
            return GestureDetector(
              onTap: () => setState(() => _genderPreference = pref),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(pref.emoji, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Text(
                      pref.displayName,
                      style: GoogleFonts.varelaRound(
                        color: isSelected ? Colors.black : Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        // Free Game Toggle
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _isFreeGame ? AppColors.success.withValues(alpha: 0.5) : AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _isFreeGame ? AppColors.success.withValues(alpha: 0.2) : AppColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(_isFreeGame ? '🆓' : '💰', style: const TextStyle(fontSize: 22)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Free Game',
                      style: GoogleFonts.varelaRound(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _isFreeGame ? 'No entry fee for players' : 'Players pay to join',
                      style: GoogleFonts.varelaRound(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _isFreeGame,
                onChanged: (v) => setState(() => _isFreeGame = v),
                activeColor: AppColors.success,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateTimeCard({
    required String icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.varelaRound(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.varelaRound(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _currentStep--),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  'Back',
                  style: GoogleFonts.varelaRound(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Consumer<GameProvider>(
              builder: (context, gameProvider, _) {
                final isLastStep = _currentStep == 2;
                return ElevatedButton(
                  onPressed: gameProvider.isLoading
                      ? null
                      : () {
                          if (isLastStep) {
                            _handleCreateGame();
                          } else {
                            setState(() => _currentStep++);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: gameProvider.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                        )
                      : Text(
                          isLastStep ? '🎮 Create Game' : 'Next',
                          style: GoogleFonts.varelaRound(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({String? hint, String? prefix}) {
    return InputDecoration(
      hintText: hint,
      prefixText: prefix,
      hintStyle: GoogleFonts.varelaRound(color: AppColors.textSecondary),
      filled: true,
      fillColor: AppColors.cardBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
    );
  }
}
