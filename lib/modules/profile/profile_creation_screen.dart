import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:system_live/services/profile_api-service.dart';

class ProfileCreationScreen extends StatefulWidget {
  const ProfileCreationScreen({
    super.key,
    this.initialProfile,
    this.pickPhotoOnOpen = false,
  });

  final Map<String, dynamic>? initialProfile;
  final bool pickPhotoOnOpen;

  @override
  State<ProfileCreationScreen> createState() => _ProfileCreationScreenState();
}

class _ProfileCreationScreenState extends State<ProfileCreationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  File? _selectedImage;
  DateTime? _dateOfBirth;
  String? _gender;
  String? _uploadedImageUrl;

  bool _isLoading = false;
  bool _isUploadingPhoto = false;

  final List<String> _genders = [
    'Male',
    'Female',
    'Other',
    'Prefer not to say',
  ];

  bool get _editing => widget.initialProfile != null;

  @override
  void initState() {
    super.initState();
    final profile = widget.initialProfile;
    if (profile != null) {
      _nameController.text = profile['full_name']?.toString() ?? '';
      _usernameController.text = (profile['username']?.toString() ?? '')
          .replaceFirst(RegExp(r'^@'), '');
      _bioController.text = profile['bio']?.toString() ?? '';
      _dateOfBirth = DateTime.tryParse(
        profile['date_of_birth']?.toString() ?? '',
      );
      final gender = profile['gender']?.toString();
      if (_genders.contains(gender)) _gender = gender;
      _uploadedImageUrl = profile['profile_image']?.toString();
    }
    if (widget.pickPhotoOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _pickProfilePhoto();
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  // SELECT PROFILE PHOTO

  Future<void> _pickProfilePhoto() async {
    if (_isUploadingPhoto || _isLoading) return;

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (image == null || !mounted) return;

      final file = File(image.path);

      if (!await file.exists()) {
        _showMessage('Selected image could not be found');
        return;
      }

      final size = await file.length();

      if (size > 5 * 1024 * 1024) {
        _showMessage('Image size cannot exceed 5 MB');
        return;
      }

      setState(() {
        _selectedImage = file;
        _uploadedImageUrl = null;
      });

      await _uploadProfilePhoto();
    } catch (error) {
      if (!mounted) return;
      _showMessage(_errorText(error));
    }
  }

  // UPLOAD PHOTO TO CLOUDINARY THROUGH BACKEND

  Future<void> _uploadProfilePhoto() async {
    if (_selectedImage == null || !mounted) return;

    setState(() => _isUploadingPhoto = true);

    try {
      final result = await ProfileApiService.instance.uploadProfilePhoto(
        _selectedImage!,
      );

      final imageUrl = result['profile_image']?.toString();

      if (imageUrl == null || imageUrl.isEmpty) {
        throw Exception('Profile image URL was not returned');
      }

      if (!mounted) return;

      setState(() {
        _uploadedImageUrl = imageUrl;
      });

      _showMessage('Profile photo uploaded successfully');
    } catch (error) {
      if (!mounted) return;
      _showMessage(_errorText(error));
    } finally {
      if (mounted) {
        setState(() => _isUploadingPhoto = false);
      }
    }
  }

  // SELECT DATE OF BIRTH

  Future<void> _selectDate() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 18),
      firstDate: DateTime(1900),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF9B5DE5),
              surface: Colors.white,
              onPrimary: Colors.white,
              onSurface: Color(0xFF29233B),
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (selected != null && mounted) {
      setState(() => _dateOfBirth = selected);
    }
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // CREATE PROFILE

  Future<void> _createProfile() async {
    if (!_formKey.currentState!.validate()) return;

    if (_dateOfBirth == null) {
      _showMessage('Please select your date of birth');
      return;
    }

    if (_gender == null) {
      _showMessage('Please select your gender');
      return;
    }

    if (_isUploadingPhoto) {
      _showMessage('Please wait for photo upload to finish');
      return;
    }

    if (_selectedImage != null && _uploadedImageUrl == null) {
      _showMessage('Please upload your profile photo again');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ProfileApiService.instance.updateMyProfile(
        fullName: _nameController.text.trim(),
        username: _usernameController.text.trim(),
        dateOfBirth: _formatDate(_dateOfBirth!),
        gender: _gender!,
        bio: _bioController.text.trim(),
      );

      if (!mounted) return;

      _showMessage(
        _editing
            ? 'Profile updated successfully!'
            : 'Profile created successfully!',
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      _showMessage(_errorText(error));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _errorText(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  // MESSAGE

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF7950B8),
      ),
    );
  }

  // PROFILE PHOTO

  Widget _buildProfilePhoto() {
    const placeholder = Icon(
      Icons.person_outline_rounded,
      size: 55,
      color: Color(0xFF8950C5),
    );
    final photo = _uploadedImageUrl ?? '';
    return Center(
      child: GestureDetector(
        onTap: _pickProfilePhoto,
        child: Stack(
          alignment: Alignment.bottomRight,
          children: [
            Container(
              height: 112,
              width: 112,
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFFF5C9E9), Color(0xFFD9C8FF)],
                ),
              ),
              child: CircleAvatar(
                backgroundColor: const Color(0xFFF2E9FF),
                backgroundImage: _selectedImage != null
                    ? FileImage(_selectedImage!)
                    : null,
                child: _selectedImage != null
                    ? null
                    : (photo.startsWith('https://') ||
                          photo.startsWith('http://'))
                    ? ClipOval(
                        child: Image.network(
                          photo,
                          width: 106,
                          height: 106,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => placeholder,
                        ),
                      )
                    : placeholder,
              ),
            ),
            Container(
              height: 34,
              width: 34,
              decoration: BoxDecoration(
                color: const Color(0xFF9B5DE5),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: _isUploadingPhoto
                  ? const Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.camera_alt_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // FORM FIELD

  Widget _buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    String? Function(String?)? validator,
    int maxLines = 1,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF29233B),
          ),
        ),
        const SizedBox(height: 9),
        TextFormField(
          controller: controller,
          validator: validator,
          maxLines: maxLines,
          maxLength: maxLength,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: const Color(0xFF9B5DE5)),
            filled: true,
            fillColor: const Color(0xFFFAF8FF),
            counterStyle: const TextStyle(color: Color(0xFF91899E)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Color(0xFFE9E1F5)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Color(0xFFE9E1F5)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(
                color: Color(0xFF9B5DE5),
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // BUILD SCREEN

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF29233B),
        title: Text(
          _editing ? 'Edit Profile' : 'Create Your Profile',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 19),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProfilePhoto(),

                const SizedBox(height: 10),

                const Center(
                  child: Text(
                    'Tap to upload profile photo',
                    style: TextStyle(
                      color: Color(0xFF9B5DE5),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                const Center(
                  child: Text(
                    'Tell us about yourself',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF29233B),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                const Center(
                  child: Text(
                    'Complete your profile to join the SYSTEM LIVE community.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Color(0xFF898196)),
                  ),
                ),

                const SizedBox(height: 30),

                _buildField(
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  controller: _nameController,
                  icon: Icons.person_outline,
                  validator: (value) {
                    if (value == null ||
                        value.trim().length < 2 ||
                        value.trim().length > 80) {
                      return 'Enter a name between 2 and 80 characters';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                _buildField(
                  label: 'Username',
                  hint: 'Choose your username',
                  controller: _usernameController,
                  icon: Icons.alternate_email,
                  validator: (value) {
                    if (value == null ||
                        !RegExp(r'^[a-zA-Z0-9_]{3,30}$')
                            .hasMatch(value.trim())) {
                      return 'Use 3-30 letters, numbers or underscores';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                const Text(
                  'Date of Birth',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF29233B),
                  ),
                ),

                const SizedBox(height: 9),

                InkWell(
                  onTap: _selectDate,
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 17,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF8FF),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: const Color(0xFFE9E1F5)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_outlined,
                          color: Color(0xFF9B5DE5),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            _dateOfBirth == null
                                ? 'Select your date of birth'
                                : '${_dateOfBirth!.day.toString().padLeft(2, '0')}/${_dateOfBirth!.month.toString().padLeft(2, '0')}/${_dateOfBirth!.year}',
                            style: TextStyle(
                              color: _dateOfBirth == null
                                  ? const Color(0xFF91899E)
                                  : const Color(0xFF29233B),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Gender',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF29233B),
                  ),
                ),

                const SizedBox(height: 9),

                DropdownButtonFormField<String>(
                  initialValue: _gender,
                  isExpanded: true,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFFAF8FF),
                    prefixIcon: const Icon(
                      Icons.people_outline,
                      color: Color(0xFF9B5DE5),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Color(0xFFE9E1F5)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Color(0xFFE9E1F5)),
                    ),
                  ),
                  hint: const Text('Select gender'),
                  items: _genders.map((gender) {
                    return DropdownMenuItem<String>(
                      value: gender,
                      child: Text(gender, overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _gender = value);
                  },
                ),

                const SizedBox(height: 20),

                _buildField(
                  label: 'Bio',
                  hint: 'Write something about yourself...',
                  controller: _bioController,
                  icon: Icons.edit_outlined,
                  maxLines: 3,
                  maxLength: 150,
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE77BC5), Color(0xFF9B5DE5)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ElevatedButton(
                      onPressed: _isLoading || _isUploadingPhoto
                          ? null
                          : _createProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        disabledBackgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 23,
                              width: 23,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              _editing ? 'Save Changes' : 'Create Profile',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
