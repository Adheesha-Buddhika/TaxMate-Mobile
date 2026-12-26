
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/user_profile.dart';
import '../theme/app_theme.dart';

import 'login_screen.dart';

class MyProfileScreen extends StatefulWidget {
  final UserProfile profile;
  final VoidCallback onEditProfile;
  final ValueChanged<UserProfile> onProfileUpdated;

  const MyProfileScreen({
    super.key,
    required this.profile,
    required this.onEditProfile,
    required this.onProfileUpdated,
  });

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  final ImagePicker _imagePicker = ImagePicker();

  // Logout confirmation and navigation
  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Log Out?'),
          content: const Text(
            'Are you sure you want to log out of your TaxMate account?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    // Navigate to Login and clear previous navigation pages
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  Future<void> _showPhotoOptions() async {
    final hasPhoto = widget.profile.profileImageBytes != null;

    final action = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Profile Photo',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 18),

                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.primaryBlue,
                  ),
                  title: const Text('Choose from Gallery'),
                  onTap: () => Navigator.pop(context, 'gallery'),
                ),

                if (hasPhoto)
                  ListTile(
                    leading: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    title: const Text(
                      'Remove Photo',
                      style: TextStyle(color: Colors.red),
                    ),
                    onTap: () => Navigator.pop(context, 'remove'),
                  ),

                ListTile(
                  leading: const Icon(Icons.close),
                  title: const Text('Cancel'),
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted) return;

    if (action == 'gallery') {
      await _pickProfileImage();
    } else if (action == 'remove') {
      final updated = widget.profile.copyWith(
        removeProfileImage: true,
      );

      widget.onProfileUpdated(updated);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile photo removed.'),
        ),
      );
    }
  }

  Future<void> _pickProfileImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 800,
      );

      if (image == null || !mounted) return;

      final imageBytes = await image.readAsBytes();

      if (!mounted) return;

      final updated = widget.profile.copyWith(
        profileImageBytes: imageBytes,
      );

      widget.onProfileUpdated(updated);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile photo updated successfully.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to select the profile photo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TaxMate Logo matching web application
          RichText(
            text: const TextSpan(
              children: [
                TextSpan(
                  text: 'Tax',
                  style: TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                TextSpan(
                  text: 'Mate',
                  style: TextStyle(
                    color: Color(0xFF2563EB),
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'My Profile',
            style: TextStyle(
              color: AppColors.darkText,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),

          const SizedBox(height: 4),

          const Text(
            'View your personal information stored in TaxMate.',
            style: TextStyle(
              color: AppColors.mutedText,
              fontSize: 14.5,
            ),
          ),

          const SizedBox(height: 24),

          // Profile photo and account information
          Row(
            children: [
              GestureDetector(
                onTap: _showPhotoOptions,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: AppColors.badgeBlueBg,
                      backgroundImage:
                          profile.profileImageBytes != null
                              ? MemoryImage(
                                  profile.profileImageBytes!,
                                )
                              : null,
                      child: profile.profileImageBytes == null
                          ? Text(
                              profile.initials,
                              style: const TextStyle(
                                color: AppColors.primaryBlue,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          : null,
                    ),

                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 27,
                        height: 27,
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.fullName,
                      style: const TextStyle(
                        color: AppColors.darkText,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 3),

                    const Text(
                      'Taxpayer account',
                      style: TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 13.5,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.badgeGreenBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: AppColors.badgeGreenText,
                            size: 14,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Personal profile',
                            style: TextStyle(
                              color: AppColors.badgeGreenText,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          const Text(
            'Tap the camera icon to change your profile photo.',
            style: TextStyle(
              color: AppColors.mutedText,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 28),

          const Text(
            'Personal Details',
            style: TextStyle(
              color: AppColors.darkText,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 4),

          const Text(
            'Your registered account information.',
            style: TextStyle(
              color: AppColors.mutedText,
              fontSize: 13.5,
            ),
          ),

          const SizedBox(height: 18),

          _ProfileDetail(
            label: 'Full Name',
            value: profile.fullName,
            icon: Icons.person_outline,
          ),

          _ProfileDetail(
            label: 'NIC Number',
            value: profile.nicNumber,
            icon: Icons.badge_outlined,
          ),

          _ProfileDetail(
            label: 'TIN Number',
            value: profile.tin.isEmpty
                ? 'Not added'
                : profile.tin,
            icon: Icons.receipt_long_outlined,
            isPlaceholder: profile.tin.isEmpty,
          ),

          _ProfileDetail(
            label: 'Email Address (Username)',
            value: profile.email,
            icon: Icons.email_outlined,
            trailing: const Icon(
              Icons.lock_outline,
              size: 17,
              color: AppColors.mutedText,
            ),
          ),

          _ProfileDetail(
            label: 'Phone Number',
            value: profile.phone,
            icon: Icons.phone_outlined,
          ),

          _ProfileDetail(
            label: 'Address',
            value: profile.address,
            icon: Icons.location_on_outlined,
          ),

          const SizedBox(height: 20),

          // Edit Profile Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: widget.onEditProfile,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit Profile'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF2563EB),
                side: const BorderSide(
                  color: Color(0xFF2563EB),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Log Out Button - Red styling
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _handleLogout,
              icon: const Icon(Icons.logout_outlined),
              label: const Text('Log Out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFDC2626),
                backgroundColor: const Color(0xFFFEF2F2),
                side: const BorderSide(
                  color: Color(0xFFFECACA),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _ProfileDetail extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isPlaceholder;
  final Widget? trailing;

  const _ProfileDetail({
    required this.label,
    required this.value,
    required this.icon,
    this.isPlaceholder = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.badgeBlueBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: AppColors.primaryBlue,
              size: 20,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  value.isEmpty ? 'Not added' : value,
                  style: TextStyle(
                    color: isPlaceholder || value.isEmpty
                        ? AppColors.mutedText
                        : AppColors.darkText,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}
