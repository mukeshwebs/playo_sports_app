import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../core/constants/app_colors.dart';

// SportsList and SkillLevels from utils/constants.dart
const List<Map<String, dynamic>> _sportsList = [
  {'name': 'Badminton', 'icon': Icons.sports_tennis, 'color': Color(0xFF00D9FF)},
  {'name': 'Football', 'icon': Icons.sports_soccer, 'color': Color(0xFFCDFF00)},
  {'name': 'Cricket', 'icon': Icons.sports_cricket, 'color': Color(0xFFFF9F43)},
  {'name': 'Tennis', 'icon': Icons.sports_tennis, 'color': Color(0xFFFF6B9D)},
  {'name': 'Basketball', 'icon': Icons.sports_basketball, 'color': Color(0xFFFF6B6B)},
  {'name': 'Swimming', 'icon': Icons.pool, 'color': Color(0xFF4ECDC4)},
  {'name': 'Table Tennis', 'icon': Icons.sports_tennis, 'color': Color(0xFFA855F7)},
  {'name': 'Volleyball', 'icon': Icons.sports_volleyball, 'color': Color(0xFFFBBC04)},
  {'name': 'Hockey', 'icon': Icons.sports_hockey, 'color': Color(0xFF64B5F6)},
  {'name': 'Boxing', 'icon': Icons.sports_mma, 'color': Color(0xFFFF4757)},
];

const List<String> _skillLevels = ['Beginner', 'Intermediate', 'Advanced', 'Professional'];

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  
  String _selectedCity = 'Bangalore';
  String _selectedSkillLevel = 'Beginner';
  final List<String> _selectedSports = [];

  final List<String> _cities = ['Bangalore', 'Chennai', 'Hyderabad', 'Mumbai', 'Delhi', 'Pune', 'Kochi'];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _handleSignUp() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedSports.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Please select at least one sport'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProvider.signUp(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        sports: _selectedSports,
        skillLevel: _selectedSkillLevel,
        city: _selectedCity,
      );

      if (success && mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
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
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '✨ Create Account',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Name
                _buildTextField(
                  controller: _nameController,
                  label: 'Full Name',
                  icon: Icons.person,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Email
                _buildTextField(
                  controller: _emailController,
                  label: 'Email',
                  icon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!value.contains('@')) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Phone
                _buildTextField(
                  controller: _phoneController,
                  label: 'Phone Number',
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your phone number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // City Dropdown
                DropdownButtonFormField<String>(
                  value: _selectedCity,
                  dropdownColor: AppColors.cardBackground,
                  style: TextStyle(color: Colors.white, fontSize: 16),
                  decoration: InputDecoration(
                    labelText: 'City',
                    labelStyle: GoogleFonts.varelaRound(
                      color: AppColors.textSecondary,
                    ),
                    prefixIcon: Icon(Icons.location_city, color: AppColors.primary),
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
                      borderSide: BorderSide(color: AppColors.primary, width: 2),
                    ),
                    filled: true,
                    fillColor: AppColors.cardBackground,
                  ),
                  items: _cities.map((city) {
                    return DropdownMenuItem(
                      value: city,
                      child: Text(city, style: TextStyle(color: Colors.white)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedCity = value!);
                  },
                ),
                const SizedBox(height: 16),
                // Skill Level
                DropdownButtonFormField<String>(
                  value: _selectedSkillLevel,
                  dropdownColor: AppColors.cardBackground,
                  style: TextStyle(color: Colors.white, fontSize: 16),
                  decoration: InputDecoration(
                    labelText: 'Skill Level',
                    labelStyle: GoogleFonts.varelaRound(
                      color: AppColors.textSecondary,
                    ),
                    prefixIcon: Icon(Icons.trending_up, color: AppColors.primary),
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
                      borderSide: BorderSide(color: AppColors.primary, width: 2),
                    ),
                    filled: true,
                    fillColor: AppColors.cardBackground,
                  ),
                  items: _skillLevels.map((level) {
                    return DropdownMenuItem(
                      value: level,
                      child: Text(level, style: TextStyle(color: Colors.white)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedSkillLevel = value!);
                  },
                ),
                const SizedBox(height: 24),
                // Sports Selection
                Text(
                  '⚽ Select your favorite sports',
                  style: GoogleFonts.varelaRound(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _sportsList.map((sport) {
                    final isSelected = _selectedSports.contains(sport['name']);
                    final sportColor = sport['color'] as Color;
                    return _SportFilterChip(
                      sport: sport,
                      isSelected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedSports.add(sport['name'] as String);
                          } else {
                            _selectedSports.remove(sport['name']);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 32),
                // Sign Up Button
                Consumer<AuthProvider>(
                  builder: (context, auth, _) {
                    return ElevatedButton(
                      onPressed: auth.isLoading ? null : _handleSignUp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: auth.isLoading
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(AppColors.onPrimary),
                              ),
                            )
                          : Text(
                              '✨ Create Account',
                              style: GoogleFonts.varelaRound(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onPrimary,
                              ),
                            ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                // Terms
                Text(
                  'By signing up, you agree to our Terms of Service and Privacy Policy',
                  style: GoogleFonts.varelaRound(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white, fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.varelaRound(
          color: AppColors.textSecondary,
        ),
        prefixIcon: Icon(icon, color: AppColors.primary),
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
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
        filled: true,
        fillColor: AppColors.cardBackground,
      ),
      validator: validator,
    );
  }
}

class _SportFilterChip extends StatelessWidget {
  final Map<String, dynamic> sport;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  const _SportFilterChip({
    super.key,
    required this.sport,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final sportColor = sport['color'] as Color;
    
    return FilterChip(
      label: Text(sport['name'] as String),
      selected: isSelected,
      onSelected: onSelected,
      selectedColor: sportColor.withValues(alpha: 0.3),
      backgroundColor: AppColors.cardBackground,
      checkmarkColor: sportColor,
      labelStyle: TextStyle(
        color: isSelected ? sportColor : AppColors.textSecondary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      side: BorderSide(
        color: isSelected ? sportColor : AppColors.border,
      ),
    );
  }
}
