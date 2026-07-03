// lib/screens/edit_profile.dart

import 'dart:io';
import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();
  final _dobController = TextEditingController();

  String _selectedGender = 'Male';
  String _selectedProfession = 'Farmer';
  String _profileImageUrl = '';
  File? _selectedImage;
  bool _isLoading = false;
  bool _isUploading = false;
  String _originalEmail = '';

  List<String> get _genders => [
    'gender_male'.tr(),
    'gender_female'.tr(),
    'gender_other'.tr(),
  ];

  List<String> get _professions => [
    'prof_farmer'.tr(),
    'prof_agronomist'.tr(),
    'prof_veterinarian'.tr(),
    'prof_researcher'.tr(),
    'prof_student'.tr(),
    'prof_other'.tr(),
  ];

  // Raw English keys for saving to Firestore (always consistent)
  final List<String> _genderKeys = ['Male', 'Female', 'Other'];
  final List<String> _professionKeys = [
    'Farmer',
    'Agronomist',
    'Veterinarian',
    'Researcher',
    'Student',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  // Convert stored English key → translated label for dropdown display
  String _translateGender(String key) {
    final index = _genderKeys.indexOf(key);
    if (index == -1) return _genders[0];
    return _genders[index];
  }

  String _translateProfession(String key) {
    final index = _professionKeys.indexOf(key);
    if (index == -1) return _professions[0];
    return _professions[index];
  }

  // Convert translated label → English key for saving
  String _genderKeyFromLabel(String label) {
    final index = _genders.indexOf(label);
    if (index == -1) return 'Male';
    return _genderKeys[index];
  }

  String _professionKeyFromLabel(String label) {
    final index = _professions.indexOf(label);
    if (index == -1) return 'Farmer';
    return _professionKeys[index];
  }

  Future<void> _fetchUserData() async {
    setState(() => _isLoading = true);
    try {
      final User? user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() => _isLoading = false);
        return;
      }

      final doc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();

      if (doc.exists) {
        setState(() {
          _nameController.text = doc['name'] ?? '';
          _emailController.text = doc['email'] ?? '';
          _originalEmail = doc['email'] ?? '';
          _phoneController.text = doc['phone'] ?? '';
          _locationController.text = doc['location'] ?? '';
          _dobController.text = doc['dob'] ?? '';
          _selectedGender = _translateGender(doc['gender'] ?? 'Male');
          _selectedProfession = _translateProfession(
            doc['profession'] ?? 'Farmer',
          );
          _profileImageUrl = doc['profileImage'] ?? '';
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      setState(() => _selectedImage = File(pickedFile.path));
      await _uploadImage();
    }
  }

  Future<void> _uploadImage() async {
    if (_selectedImage == null) return;
    setState(() => _isUploading = true);
    try {
      _profileImageUrl = _selectedImage!.path;
      setState(() {});
    } catch (e) {
      debugPrint('Upload error: $e');
    } finally {
      setState(() => _isUploading = false);
    }
  }

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder:
          (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(primary: Color(0xff4CAF50)),
            ),
            child: child!,
          ),
    );
    if (picked != null) {
      setState(() {
        _dobController.text = "${picked.day}-${picked.month}-${picked.year}";
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final User? user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('user_not_logged_in'.tr())));
        }
        setState(() => _isLoading = false);
        return;
      }

      final String newEmail = _emailController.text.trim();
      final bool emailChanged = newEmail != _originalEmail;

      await FirebaseFirestore.instance.collection('users').doc(user.uid).update(
        {
          'name': _nameController.text.trim(),
          'email': newEmail,
          'phone': _phoneController.text.trim(),
          'location': _locationController.text.trim(),
          'dob': _dobController.text.trim(),
          // Always save English key to Firestore
          'gender': _genderKeyFromLabel(_selectedGender),
          'profession': _professionKeyFromLabel(_selectedProfession),
          'profileImage': _profileImageUrl,
          'updatedAt': FieldValue.serverTimestamp(),
        },
      );

      if (emailChanged && newEmail.isNotEmpty) {
        try {
          await user.verifyBeforeUpdateEmail(newEmail);
        } on FirebaseAuthException catch (e) {
          if (e.code == 'requires-recent-login') {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('relogin_to_update_email'.tr()),
                  backgroundColor: Colors.orange,
                ),
              );
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${'email_update_failed'.tr()}: ${e.message}'),
                ),
              );
            }
          }
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('profile_updated'.tr())));
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${'error_updating_profile'.tr()}: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = context.locale.languageCode == 'ur';

    return Directionality(
      textDirection: isUrdu ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xffF8F9FA),
        appBar: AppBar(
          backgroundColor: const Color(0xff4CAF50),
          elevation: 0,
          automaticallyImplyLeading: false,
          centerTitle: true,
          title: Text(
            'edit_profile'.tr(),
            style: const TextStyle(color: Colors.white),
          ),
        ),
        body:
            _isLoading
                ? const Center(
                  child: CircularProgressIndicator(color: Color(0xff4CAF50)),
                )
                : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // ── Profile Image ──────────────────
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 60,
                              backgroundColor: Colors.grey.shade200,
                              backgroundImage:
                                  _selectedImage != null
                                      ? FileImage(_selectedImage!)
                                      : (_profileImageUrl.isNotEmpty
                                              ? NetworkImage(_profileImageUrl)
                                              : null)
                                          as ImageProvider?,
                              child:
                                  (_selectedImage == null &&
                                          _profileImageUrl.isEmpty)
                                      ? Icon(
                                        Icons.person,
                                        size: 60,
                                        color: Colors.grey.shade400,
                                      )
                                      : null,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: _pickImage,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(
                                    color: Color(0xff4CAF50),
                                    shape: BoxShape.circle,
                                  ),
                                  child:
                                      _isUploading
                                          ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                          : const Icon(
                                            Icons.camera_alt,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),

                        _buildTextField(
                          _nameController,
                          'full_name'.tr(),
                          Icons.person_outline,
                        ),
                        const SizedBox(height: 16),

                        _buildTextField(
                          _emailController,
                          'email'.tr(),
                          Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 16),

                        _buildTextField(
                          _phoneController,
                          'phone_number'.tr(),
                          Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),

                        _buildTextField(
                          _locationController,
                          'location'.tr(),
                          Icons.location_on_outlined,
                        ),
                        const SizedBox(height: 16),

                        GestureDetector(
                          onTap: _selectDate,
                          child: AbsorbPointer(
                            child: _buildTextField(
                              _dobController,
                              'date_of_birth'.tr(),
                              Icons.cake_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        _buildDropdown(
                          label: 'gender'.tr(),
                          value: _selectedGender,
                          items: _genders,
                          icon: Icons.person_outline,
                          onChanged:
                              (value) =>
                                  setState(() => _selectedGender = value!),
                        ),
                        const SizedBox(height: 16),

                        _buildDropdown(
                          label: 'profession'.tr(),
                          value: _selectedProfession,
                          items: _professions,
                          icon: Icons.work_outline,
                          onChanged:
                              (value) =>
                                  setState(() => _selectedProfession = value!),
                        ),
                        const SizedBox(height: 30),

                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _saveProfile,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff4CAF50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child:
                                _isLoading
                                    ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                    : Text(
                                      'save_changes'.tr(),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xff4CAF50)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: (value) {
        if (label == 'email'.tr() && value != null && value.isNotEmpty) {
          if (!value.contains('@') || !value.contains('.')) {
            return 'valid_email_error'.tr();
          }
        }
        if (value == null || value.isEmpty) {
          return '${'please_enter'.tr()} $label';
        }
        return null;
      },
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required IconData icon,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xff4CAF50)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      items:
          items
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
      onChanged: onChanged,
    );
  }
}
