import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../../models/buddy_post_model.dart';
import '../../providers/social_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../utils/constants.dart' hide AppColors;

class CreateBuddyPostScreen extends StatefulWidget {
  const CreateBuddyPostScreen({super.key});

  @override
  State<CreateBuddyPostScreen> createState() => _CreateBuddyPostScreenState();
}

class _CreateBuddyPostScreenState extends State<CreateBuddyPostScreen> {
  late ConfettiController _confettiController;
  final _formKey = GlobalKey<FormState>();
  
  String _selectedSport = 'Badminton';
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _areaController = TextEditingController();
  
  GenderPreference _genderPreference = GenderPreference.all;
  String _skillLevel = 'All Levels';
  bool _isFree = true;
  double _price = 100;
  String _preferredTime = 'Flexible';
  final Set<String> _preferredDays = {};
  
  bool _isLoading = false;

  final List<String> _skillLevels = ['Beginner', 'Intermediate', 'Advanced', 'All Levels'];
  final List<String> _times = ['Morning', 'Afternoon', 'Evening', 'Night', 'Flexible'];
  final List<String> _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close, color: Colors.white),
        ),
        title: Text(
          '🔍 Find a Buddy',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sport Selection
                  _buildSectionTitle('🏆 Select Sport'),
                  const SizedBox(height: 12),
                  _buildSportGrid(),
                  const SizedBox(height: 24),
                  
                  // Title
                  _buildSectionTitle('✏️ Post Title'),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _titleController,
                    hint: 'e.g., Looking for badminton partner',
                    maxLength: 50,
                  ),
                  const SizedBox(height: 24),
                  
                  // Description
                  _buildSectionTitle('📝 Description'),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _descriptionController,
                    hint: 'Tell others what you\'re looking for...',
                    maxLines: 4,
                    maxLength: 200,
                  ),
                  const SizedBox(height: 24),
                  
                  // Location
                  _buildSectionTitle('📍 Your Area'),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _areaController,
                    hint: 'e.g., Koramangala, Bangalore',
                  ),
                  const SizedBox(height: 24),
                  
                  // Gender Preference
                  _buildSectionTitle('👥 Who Can Join?'),
                  const SizedBox(height: 12),
                  _buildGenderSelector(),
                  const SizedBox(height: 24),
                  
                  // Skill Level
                  _buildSectionTitle('⭐ Skill Level'),
                  const SizedBox(height: 12),
                  _buildSkillSelector(),
                  const SizedBox(height: 24),
                  
                  // Pricing
                  _buildSectionTitle('💰 Pricing'),
                  const SizedBox(height: 12),
                  _buildPricingSelector(),
                  const SizedBox(height: 24),
                  
                  // Preferred Days
                  _buildSectionTitle('📅 Preferred Days'),
                  const SizedBox(height: 12),
                  _buildDaysSelector(),
                  const SizedBox(height: 24),
                  
                  // Preferred Time
                  _buildSectionTitle('🕐 Preferred Time'),
                  const SizedBox(height: 12),
                  _buildTimeSelector(),
                  const SizedBox(height: 40),
                  
                  // Post Button
                  _buildPostButton(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          
          // Confetti
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                AppColors.primary,
                AppColors.secondary,
                Colors.pink,
                Colors.orange,
                Colors.purple,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.varelaRound(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    int? maxLength,
  }) {
    return TextFormField(
      controller: controller,
      style: GoogleFonts.varelaRound(color: Colors.white),
      maxLines: maxLines,
      maxLength: maxLength,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.varelaRound(color: AppColors.textSecondary),
        filled: true,
        fillColor: AppColors.cardBackground,
        counterStyle: GoogleFonts.varelaRound(color: AppColors.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.all(16),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'This field is required';
        }
        return null;
      },
    );
  }

  Widget _buildSportGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.9,
      ),
      itemCount: SportsList.sports.length > 8 ? 8 : SportsList.sports.length,
      itemBuilder: (context, index) {
        final sport = SportsList.sports[index];
        final isSelected = sport['name'] == _selectedSport;
        
        return GestureDetector(
          onTap: () => setState(() => _selectedSport = sport['name']!),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected 
                  ? AppColors.primary.withValues(alpha: 0.2) 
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
                  sport['emoji']!,
                  style: const TextStyle(fontSize: 28),
                ),
                const SizedBox(height: 4),
                Text(
                  sport['name']!,
                  style: GoogleFonts.varelaRound(
                    color: isSelected ? AppColors.primary : Colors.white,
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGenderSelector() {
    return Row(
      children: GenderPreference.values.map((pref) {
        final isSelected = _genderPreference == pref;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _genderPreference = pref),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(
                right: pref != GenderPreference.values.last ? 12 : 0,
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: isSelected 
                    ? _getGenderColor(pref).withValues(alpha: 0.2)
                    : AppColors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? _getGenderColor(pref) : AppColors.border,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    pref.emoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pref.displayName,
                    style: GoogleFonts.varelaRound(
                      color: isSelected ? _getGenderColor(pref) : Colors.white,
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _getGenderColor(GenderPreference pref) {
    switch (pref) {
      case GenderPreference.maleOnly:
        return Colors.blue;
      case GenderPreference.femaleOnly:
        return Colors.pink;
      case GenderPreference.all:
        return AppColors.primary;
    }
  }

  Widget _buildSkillSelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _skillLevels.map((level) {
        final isSelected = _skillLevel == level;
        return ChoiceChip(
          label: Text(level),
          selected: isSelected,
          onSelected: (selected) {
            if (selected) setState(() => _skillLevel = level);
          },
          selectedColor: AppColors.primary,
          backgroundColor: AppColors.cardBackground,
          side: BorderSide(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
          labelStyle: GoogleFonts.varelaRound(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontSize: 13,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPricingSelector() {
    return Column(
      children: [
        // Free/Paid toggle
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _isFree = true),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: _isFree 
                        ? AppColors.success.withValues(alpha: 0.2)
                        : AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _isFree ? AppColors.success : AppColors.border,
                      width: _isFree ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text('🆓', style: TextStyle(fontSize: 28)),
                      const SizedBox(height: 4),
                      Text(
                        'Free',
                        style: GoogleFonts.varelaRound(
                          color: _isFree ? AppColors.success : Colors.white,
                          fontWeight: _isFree ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _isFree = false),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: !_isFree 
                        ? AppColors.primary.withValues(alpha: 0.2)
                        : AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: !_isFree ? AppColors.primary : AppColors.border,
                      width: !_isFree ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text('💰', style: TextStyle(fontSize: 28)),
                      const SizedBox(height: 4),
                      Text(
                        'Paid',
                        style: GoogleFonts.varelaRound(
                          color: !_isFree ? AppColors.primary : Colors.white,
                          fontWeight: !_isFree ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        
        // Price slider (if paid)
        if (!_isFree) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Price per session',
                      style: GoogleFonts.varelaRound(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '₹${_price.toInt()}',
                      style: GoogleFonts.varelaRound(
                        color: AppColors.primary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _price,
                  min: 50,
                  max: 1000,
                  divisions: 19,
                  activeColor: AppColors.primary,
                  inactiveColor: AppColors.surface,
                  onChanged: (value) => setState(() => _price = value),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDaysSelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _days.map((day) {
        final isSelected = _preferredDays.contains(day);
        return FilterChip(
          label: Text(day.substring(0, 3)),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              if (selected) {
                _preferredDays.add(day);
              } else {
                _preferredDays.remove(day);
              }
            });
          },
          selectedColor: AppColors.secondary.withValues(alpha: 0.3),
          backgroundColor: AppColors.cardBackground,
          checkmarkColor: AppColors.secondary,
          side: BorderSide(
            color: isSelected ? AppColors.secondary : AppColors.border,
          ),
          labelStyle: GoogleFonts.varelaRound(
            color: isSelected ? AppColors.secondary : AppColors.textSecondary,
            fontSize: 12,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTimeSelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _times.map((time) {
        final isSelected = _preferredTime == time;
        return ChoiceChip(
          label: Text('${_getTimeEmoji(time)} $time'),
          selected: isSelected,
          onSelected: (selected) {
            if (selected) setState(() => _preferredTime = time);
          },
          selectedColor: AppColors.primary,
          backgroundColor: AppColors.cardBackground,
          side: BorderSide(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
          labelStyle: GoogleFonts.varelaRound(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontSize: 12,
          ),
        );
      }).toList(),
    );
  }

  String _getTimeEmoji(String time) {
    switch (time) {
      case 'Morning':
        return '🌅';
      case 'Afternoon':
        return '☀️';
      case 'Evening':
        return '🌆';
      case 'Night':
        return '🌙';
      default:
        return '🕐';
    }
  }

  Widget _buildPostButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _createPost,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                '🚀 Post & Find Buddies',
                style: GoogleFonts.varelaRound(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Future<void> _createPost() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    final post = BuddyPostModel(
      id: 'bp_${DateTime.now().millisecondsSinceEpoch}',
      userId: '1', // Current user ID
      userName: 'You', // Will be replaced with actual user
      sport: _selectedSport,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      genderPreference: _genderPreference,
      skillLevel: _skillLevel,
      isFree: _isFree,
      pricePerSession: _isFree ? null : _price,
      area: _areaController.text.split(',').first.trim(),
      city: _areaController.text.contains(',') 
          ? _areaController.text.split(',').last.trim() 
          : 'Bangalore',
      preferredDays: _preferredDays.toList(),
      preferredTime: _preferredTime,
      createdAt: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(days: 30)),
    );
    
    try {
      await context.read<SocialProvider>().createBuddyPost(post);
      
      _confettiController.play();
      
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '🎉 Buddy post created! Let\'s find you some partners!',
              style: GoogleFonts.varelaRound(),
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e', style: GoogleFonts.varelaRound()),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
    
    if (mounted) setState(() => _isLoading = false);
  }
}
