import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/booking_controller.dart';
import '../../controllers/ProfileController.dart';

class ProfileScreen extends StatefulWidget {
  final AuthController authController;

  const ProfileScreen({super.key, required this.authController});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _oldPasswordCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  File? _pickedImage;
  bool _isSaving = false;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _oldPasswordCtrl.dispose();
    _newPasswordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ProfileController profileController) async {
    final picked = await profileController.pickImage();
    if (picked != null) setState(() => _pickedImage = picked);
  }

  Future<void> _saveProfile(
      String userId,
      ProfileController profileController,
      AuthController authController,
      ) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      String? avatarUrl;
      if (_pickedImage != null) {
        avatarUrl = await profileController.uploadImageToCloudinary(_pickedImage!);
        if (avatarUrl == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Image upload failed")),
          );
          setState(() => _isSaving = false);
          return;
        }
      }

      // Vérification mot de passe
      if (_newPasswordCtrl.text.trim() != _confirmPasswordCtrl.text.trim()) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Les mots de passe ne correspondent pas")),
        );
        setState(() => _isSaving = false);
        return;
      }

      final success = await profileController.updateProfile(
        username: _usernameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        oldPassword: _oldPasswordCtrl.text.trim().isEmpty ? null : _oldPasswordCtrl.text.trim(),
        newPassword: _newPasswordCtrl.text.trim().isEmpty ? null : _newPasswordCtrl.text.trim(),
        confirmPassword: _confirmPasswordCtrl.text.trim().isEmpty ? null : _confirmPasswordCtrl.text.trim(),
        avatarUrl: avatarUrl,
      );

      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Save failed")),
        );
        return;
      }

      // Update local user object
      final u = authController.currentUser!;
      u.username = _usernameCtrl.text.trim();
      u.email = _emailCtrl.text.trim();
      if (avatarUrl != null) u.avatarUrl = avatarUrl;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => _isSaving = false);
      _oldPasswordCtrl.clear();
      _newPasswordCtrl.clear();
      _confirmPasswordCtrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = widget.authController;
    final bookingController = Provider.of<BookingController>(context, listen: false);
    final user = authController.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("My Profile")),
        body: const Center(child: Text("No user logged in")),
      );
    }

    _usernameCtrl.text = user.username;
    _emailCtrl.text = user.email;

    final profileController = ProfileController(user.id);
    final bookingsCount = bookingController.bookings.length;

    return Scaffold(
      appBar: AppBar(title: const Text("My Profile"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Profil Header
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 45,
                          backgroundImage: _pickedImage != null
                              ? FileImage(_pickedImage!)
                              : (user.avatarUrl != null
                              ? NetworkImage(user.avatarUrl!)
                              : AssetImage(profileController.getStaticProfileImage())) as ImageProvider,
                        ),
                        Positioned(
                          right: -6,
                          bottom: -6,
                          child: IconButton(
                            onPressed: () => _pickImage(profileController),
                            icon: const CircleAvatar(
                              radius: 16,
                              backgroundColor: Colors.white,
                              child: Icon(Icons.camera_alt, size: 18, color: Colors.black),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.username,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 5),
                          Text(user.email, style: const TextStyle(color: Colors.black54)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Chip(label: Text("$bookingsCount bookings")),
                              const SizedBox(width: 8),
                              Chip(label: Text(user.role)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Formulaire de mise à jour
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _usernameCtrl,
                        decoration: const InputDecoration(
                          labelText: "Username",
                          prefixIcon: Icon(Icons.person),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty ? "Enter username" : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emailCtrl,
                        decoration: const InputDecoration(
                          labelText: "Email",
                          prefixIcon: Icon(Icons.email),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty ? "Enter email" : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _oldPasswordCtrl,
                        decoration: const InputDecoration(
                          labelText: "Ancien mot de passe",
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _newPasswordCtrl,
                        decoration: const InputDecoration(
                          labelText: "Nouveau mot de passe",
                          prefixIcon: Icon(Icons.lock),
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _confirmPasswordCtrl,
                        decoration: const InputDecoration(
                          labelText: "Confirmer le nouveau mot de passe",
                          prefixIcon: Icon(Icons.lock),
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _isSaving
                            ? null
                            : () => _saveProfile(user.id, profileController, authController),
                        child: _isSaving
                            ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                            : const Text("Save changes"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Logout
            Card(
              child: ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text("Logout"),
                onTap: () {
                  authController.logout();
                  Navigator.pushReplacementNamed(context, "/login");
                },
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
