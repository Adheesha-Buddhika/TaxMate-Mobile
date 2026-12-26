
import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../theme/app_theme.dart';

class EditProfileScreen extends StatefulWidget {
  final UserProfile profile;

  const EditProfileScreen({
    super.key,
    required this.profile,
  });

  @override
  State<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _nicController;
  late final TextEditingController _tinController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;

  @override
  void initState() {
    super.initState();

    _nameController =
        TextEditingController(text: widget.profile.fullName);

    _nicController =
        TextEditingController(text: widget.profile.nicNumber);

    _tinController =
        TextEditingController(text: widget.profile.tin);

    _emailController =
        TextEditingController(text: widget.profile.email);

    _phoneController =
        TextEditingController(text: widget.profile.phone);

    _addressController =
        TextEditingController(text: widget.profile.address);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nicController.dispose();
    _tinController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (_formKey.currentState!.validate()) {
      final updated = widget.profile.copyWith(
        fullName: _nameController.text.trim(),
        nicNumber: _nicController.text.trim(),
        tin: _tinController.text.trim(),

        // Email is intentionally not updated.
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile changes saved.'),
        ),
      );

      Navigator.pop(context, updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // TaxMate logo matching web application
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
                  'Edit Profile',
                  style: TextStyle(
                    color: AppColors.darkText,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),

                const SizedBox(height: 4),

                const Text(
                  'Update your personal details.',
                  style: TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 14.5,
                  ),
                ),

                const SizedBox(height: 22),

                _buildLabeledInput(
                  label: 'Full name',
                  controller: _nameController,
                  hint: 'Enter your full name',
                ),

                _buildLabeledInput(
                  label: 'NIC number',
                  controller: _nicController,
                  hint: 'Enter your NIC number',
                ),

                _buildLabeledInput(
                  label: 'TIN',
                  controller: _tinController,
                  hint: 'Enter your TIN',
                  requiredField: false,
                ),

                // Email address - read only
                _buildLabeledInput(
                  label: 'Email address (Username)',
                  controller: _emailController,
                  hint: 'Your registered email address',
                  readOnly: true,
                  suffixIcon: const Icon(
                    Icons.lock_outline,
                    color: AppColors.mutedText,
                    size: 20,
                  ),
                ),

                _buildLabeledInput(
                  label: 'Phone number',
                  controller: _phoneController,
                  hint: 'Enter your phone number',
                  keyboardType: TextInputType.phone,
                ),

                _buildLabeledInput(
                  label: 'Address',
                  controller: _addressController,
                  hint: 'Enter your address',
                ),

                const SizedBox(height: 10),

                // Save Changes - Blue web application style
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _handleSave,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text('Save Changes'),
                  ),
                ),

                const SizedBox(height: 12),

                // Cancel - Blue outlined web application style
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF2563EB),
                      backgroundColor: Colors.white,
                      side: const BorderSide(
                        color: Color(0xFF2563EB),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Your email address is used as your unique account username and cannot be changed here.',
                  style: TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabeledInput({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    bool requiredField = true,
    bool readOnly = false,
    Widget? suffixIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.mutedText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 6),

          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            readOnly: readOnly,
            enableInteractiveSelection: !readOnly,
            decoration: InputDecoration(
              hintText: hint,
              suffixIcon: suffixIcon,
              filled: readOnly,
              fillColor: readOnly
                  ? AppColors.softSurfaceGray
                  : null,
            ),
            validator: requiredField
                ? (val) =>
                    (val == null || val.trim().isEmpty)
                        ? 'Please enter $label'
                        : null
                : null,
          ),
        ],
      ),
    );
  }
}
