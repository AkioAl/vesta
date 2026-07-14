import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/main_background.dart';
import '../../shared/widgets/premium_card.dart';
import '../../data/services/auth_service.dart';
import 'personal_information_screen.dart';
import 'change_password_screen.dart';
import 'profile_photo_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  @override
  Widget build(BuildContext context) {
    return MainBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'Profile',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Builder(
              builder: (context) {
                final user = AuthService.getCurrentUser();

                return Column(
                  children: [
                    // Top Section
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.accentBlue.withValues(alpha: 0.25),
                          width: 1.5,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 44,
                        backgroundColor: AppColors.accentBlue.withValues(
                          alpha: 0.10,
                        ),
                        backgroundImage: user?.profilePhotoPath != null && user!.profilePhotoPath!.isNotEmpty
                            ? FileImage(File(user.profilePhotoPath!))
                            : null,
                        child: user?.profilePhotoPath == null || user!.profilePhotoPath!.isEmpty
                            ? const Icon(
                                Icons.person,
                                size: 44,
                                color: AppColors.textPrimary,
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user?.name ?? 'User',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontSize: 22, letterSpacing: 0.1),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      user?.email ?? '',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.textCaption,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: AppColors.accentBlue.withValues(alpha: 0.70),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
                      ),
                      child: Text(
                        'Edit Profile',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.accentBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Groups
                    _buildGroupTitle(context, 'Account'),
                    _buildMenuCard([
                      _buildMenuItem(
                        context,
                        Icons.person_outline,
                        'Personal Information',
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const PersonalInformationScreen()),
                          );
                          setState(() {});
                        },
                      ),
                      _buildDivider(),
                      _buildMenuItem(
                        context,
                        Icons.lock_outline,
                        'Change Password',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
                          );
                        },
                      ),
                      _buildDivider(),
                      _buildMenuItem(
                        context,
                        Icons.photo_camera_outlined,
                        'Profile Photo',
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ProfilePhotoScreen()),
                          );
                          setState(() {});
                        },
                      ),
                    ]),
                    const SizedBox(height: 24),

                    _buildGroupTitle(context, 'Preferences'),
                    _buildMenuCard([
                      _buildMenuItem(
                        context,
                        Icons.notifications_none,
                        'Notifications',
                        trailing: Switch(
                          value: true,
                          onChanged: (val) {},
                          activeColor: AppColors.accentBlue,
                        ),
                      ),
                      _buildDivider(),
                      _buildMenuItem(
                        context,
                        Icons.language,
                        'Language',
                        trailingValue: 'English',
                      ),
                    ]),
                    const SizedBox(height: 24),

                    _buildGroupTitle(context, 'Others'),
                    _buildMenuCard([
                      _buildMenuItem(
                        context,
                        Icons.info_outline,
                        'About VESTA',
                      ),
                      _buildDivider(),
                      _buildMenuItem(
                        context,
                        Icons.logout,
                        'Log Out',
                        isDestructive: true,
                        showChevron: false,
                        onTap: () async {
                          await AuthService.logout();
                          if (!context.mounted) return;
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            '/login',
                            (route) => false,
                          );
                        },
                      ),
                    ]),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGroupTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(List<Widget> children) {
    return PremiumCard(
      padding: EdgeInsets.zero,
      child: Column(children: children),
    );
  }

  Widget _buildDivider() {
    return const Divider(color: AppColors.border, height: 1, indent: 56);
  }

  Widget _buildMenuItem(
    BuildContext context,
    IconData icon,
    String label, {
    Widget? trailing,
    String? trailingValue,
    bool showChevron = true,
    bool isDestructive = false,
    VoidCallback? onTap,
  }) {
    final color = isDestructive ? AppColors.accentRed : AppColors.textPrimary;
    return InkWell(
      onTap: onTap ?? () {},
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Row(
          children: [
            Icon(
              icon,
              color:
                  isDestructive ? AppColors.accentRed : AppColors.textSecondary,
              size: 22,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: color,
                  fontWeight:
                      isDestructive ? FontWeight.w600 : FontWeight.normal,
                  letterSpacing: 0.1,
                ),
              ),
            ),
            if (trailingValue != null) ...[
              Text(
                trailingValue,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: AppColors.textCaption),
              ),
              const SizedBox(width: 8),
            ],
            if (trailing != null) trailing,
            if (showChevron && trailing == null)
              const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
