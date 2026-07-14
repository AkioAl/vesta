import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/main_background.dart';
import '../../data/services/auth_service.dart';

class ProfilePhotoScreen extends StatefulWidget {
  const ProfilePhotoScreen({super.key});

  @override
  State<ProfilePhotoScreen> createState() => _ProfilePhotoScreenState();
}

class _ProfilePhotoScreenState extends State<ProfilePhotoScreen> {
  String? _currentPhotoPath;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _currentPhotoPath = AuthService.getCurrentUser()?.profilePhotoPath;
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        await AuthService.updateProfilePhoto(image.path);
        if (mounted) {
          setState(() {
            _currentPhotoPath = image.path;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile photo updated')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MainBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'Profile Photo',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 20),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.accentBlue.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: ClipOval(
                    child: _currentPhotoPath != null
                        ? Image.file(
                            File(_currentPhotoPath!),
                            fit: BoxFit.cover,
                          )
                        : Container(
                            color: AppColors.accentBlue.withValues(alpha: 0.1),
                            child: const Icon(
                              Icons.person,
                              size: 80,
                              color: AppColors.textPrimary,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Choose from Gallery'),
                    onPressed: () => _pickImage(ImageSource.gallery),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Take a Photo'),
                    onPressed: () => _pickImage(ImageSource.camera),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.accentBlue.withValues(alpha: 0.70)),
                    ),
                  ),
                ),
                const Spacer(),
                if (_currentPhotoPath != null)
                  TextButton.icon(
                    icon: const Icon(Icons.delete_outline, color: AppColors.accentRed),
                    label: Text(
                      'Remove Photo',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.accentRed),
                    ),
                    onPressed: () async {
                      await AuthService.updateProfilePhoto('');
                      setState(() {
                        _currentPhotoPath = null;
                      });
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
