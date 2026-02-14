import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _emailNotifications = true;
  bool _gameReminders = true;
  bool _chatNotifications = true;
  bool _marketingEmails = false;
  bool _locationSharing = true;
  bool _profileVisibility = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('⚙️ Settings', style: GoogleFonts.varelaRound(fontSize: 20, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Notifications Section
          _buildSectionTitle('🔔 Notifications'),
          _SettingsSwitchTile(
            title: 'Push Notifications',
            subtitle: 'Receive push notifications',
            icon: Icons.notifications_outlined,
            value: _notificationsEnabled,
            onChanged: (value) => setState(() => _notificationsEnabled = value),
          ),
          _SettingsSwitchTile(
            title: 'Email Notifications',
            subtitle: 'Receive email updates',
            icon: Icons.email_outlined,
            value: _emailNotifications,
            onChanged: (value) => setState(() => _emailNotifications = value),
          ),
          _SettingsSwitchTile(
            title: 'Game Reminders',
            subtitle: 'Get reminded before games',
            icon: Icons.alarm_outlined,
            value: _gameReminders,
            onChanged: (value) => setState(() => _gameReminders = value),
          ),
          _SettingsSwitchTile(
            title: 'Chat Notifications',
            subtitle: 'Get notified for new messages',
            icon: Icons.chat_bubble_outline,
            value: _chatNotifications,
            onChanged: (value) => setState(() => _chatNotifications = value),
          ),
          _SettingsSwitchTile(
            title: 'Marketing Emails',
            subtitle: 'Receive promotional emails',
            icon: Icons.campaign_outlined,
            value: _marketingEmails,
            onChanged: (value) => setState(() => _marketingEmails = value),
          ),

          const SizedBox(height: 24),

          // Privacy Section
          _buildSectionTitle('🔒 Privacy'),
          _SettingsSwitchTile(
            title: 'Location Sharing',
            subtitle: 'Show your location to others',
            icon: Icons.location_on_outlined,
            value: _locationSharing,
            onChanged: (value) => setState(() => _locationSharing = value),
          ),
          _SettingsSwitchTile(
            title: 'Profile Visibility',
            subtitle: 'Make your profile visible to others',
            icon: Icons.visibility_outlined,
            value: _profileVisibility,
            onChanged: (value) => setState(() => _profileVisibility = value),
          ),
          _SettingsListTile(
            title: 'Blocked Users',
            subtitle: 'Manage blocked users',
            icon: Icons.block,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Blocked users coming soon')),
              );
            },
          ),

          const SizedBox(height: 24),

          // Account Section
          _buildSectionTitle('👤 Account'),
          _SettingsListTile(
            title: 'Change Phone Number',
            subtitle: 'Update your phone number',
            icon: Icons.phone_outlined,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Change phone coming soon')),
              );
            },
          ),
          _SettingsListTile(
            title: 'Delete Account',
            subtitle: 'Permanently delete your account',
            icon: Icons.delete_outline,
            isDestructive: true,
            onTap: () => _showDeleteAccountDialog(),
          ),

          const SizedBox(height: 24),

          // App Section
          _buildSectionTitle('📱 App'),
          _SettingsListTile(
            title: 'Clear Cache',
            subtitle: 'Free up storage space',
            icon: Icons.cleaning_services_outlined,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Cache cleared'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
          ),
          _SettingsListTile(
            title: 'App Version',
            subtitle: '1.0.0',
            icon: Icons.info_outline,
            showArrow: false,
            onTap: () {},
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: GoogleFonts.varelaRound(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => const _DeleteAccountDialog(),
    );
  }
}

class _SettingsSwitchTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: SwitchListTile(
        title: Text(title, style: GoogleFonts.varelaRound(color: Colors.white)),
        subtitle: Text(subtitle, style: GoogleFonts.varelaRound(color: AppColors.textSecondary)),
        secondary: Icon(icon, color: AppColors.textSecondary),
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primary,
      ),
    );
  }
}

class _SettingsListTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool isDestructive;
  final bool showArrow;

  const _SettingsListTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.isDestructive = false,
    this.showArrow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isDestructive ? AppColors.error : AppColors.textSecondary,
        ),
        title: Text(
          title,
          style: GoogleFonts.varelaRound(
            color: isDestructive ? AppColors.error : Colors.white,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.varelaRound(
            color: isDestructive ? AppColors.error.withValues(alpha: 0.7) : AppColors.textSecondary,
          ),
        ),
        trailing: showArrow
            ? Icon(
                Icons.chevron_right,
                color: isDestructive ? AppColors.error : AppColors.textSecondary,
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}

class _DeleteAccountDialog extends StatelessWidget {
  const _DeleteAccountDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Delete Account?', style: GoogleFonts.varelaRound(color: Colors.white)),
      content: Text(
        'This action cannot be undone. All your data including games, bookings, and connections will be permanently deleted.',
        style: GoogleFonts.varelaRound(color: AppColors.textSecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Account deletion requested'),
                backgroundColor: AppColors.error,
              ),
            );
          },
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
