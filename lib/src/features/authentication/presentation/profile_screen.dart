// lib/src/features/authentication/presentation/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:wounded_heroes_app/src/features/authentication/data/auth_repository.dart';
import 'package:wounded_heroes_app/src/features/authentication/data/user_repository.dart';
import 'package:wounded_heroes_app/src/features/authentication/domain/user_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthRepository _authRepo = AuthRepository();
  final UserRepository _userRepo = UserRepository();
  final _nameController = TextEditingController();

  late Future<UserProfile?> _userProfileFuture;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _userProfileFuture = _userRepo.getUserProfile(_authRepo.currentUser!.uid);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _sendPasswordResetEmail() async {
    final email = _authRepo.currentUser?.email;
    if (email == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: No active user email found.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _authRepo.sendPasswordResetEmail(email: email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password reset link sent to your email.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send reset email: ${e.toString()}'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveChanges(UserProfile currentUserProfile) async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Name cannot be empty.')));
      return;
    }
    setState(() {
      _isLoading = true;
    });

    final updatedProfile = UserProfile(
      uid: currentUserProfile.uid,
      email: currentUserProfile.email,
      name: _nameController.text.trim(),
      serviceType: currentUserProfile.serviceType,
      role: currentUserProfile.role,
    );

    try {
      await _userRepo.updateUserProfile(updatedProfile);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully.')),
        );
        setState(() {
          _userProfileFuture = _userRepo.getUserProfile(
            _authRepo.currentUser!.uid,
          );
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color accentColor = primaryColor;
    final Color darkText = Colors.grey.shade800;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'My Profile & Settings',
          style: TextStyle(color: Color.fromARGB(255, 13, 109, 16)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: primaryColor,
      ),
      body: FutureBuilder<UserProfile?>(
        future: _userProfileFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Could not load profile: ${snapshot.error}.'),
            );
          }

          final userProfile = snapshot.data!;
          if (_nameController.text.isEmpty) {
            _nameController.text = userProfile.name;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionTitle(context, 'Personal Details'),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: Icon(
                              Icons.person_outline,
                              color: primaryColor,
                            ),
                          ),
                          style: TextStyle(color: darkText),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          icon: Icon(Icons.lock_outline, color: accentColor),
                          label: const Text('Change Password'),
                          onPressed: _isLoading
                              ? null
                              : _sendPasswordResetEmail,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: accentColor,
                            side: BorderSide(
                              color: accentColor.withOpacity(0.5),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  backgroundColor: primaryColor,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => _saveChanges(userProfile),
                                child: const Text('SAVE CHANGES'),
                              ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                _buildSectionTitle(context, 'Account Information'),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildReadOnlyField(
                          context,
                          label: 'Service Status',
                          value: userProfile.serviceType,
                          icon: Icons.military_tech_outlined,
                          iconColor: primaryColor,
                          valueColor: darkText,
                        ),
                        _buildReadOnlyField(
                          context,
                          label: 'Account Role',
                          value: userProfile.role.capitalize(),
                          icon: userProfile.role == 'admin'
                              ? Icons.security_outlined
                              : Icons.verified_user_outlined,
                          iconColor: primaryColor,
                          valueColor: userProfile.role == 'admin'
                              ? primaryColor
                              : darkText,
                        ),
                        _buildReadOnlyField(
                          context,
                          label: 'Primary Email',
                          value: userProfile.email,
                          icon: Icons.email_outlined,
                          trailingIcon: Icons.lock_outline,
                          iconColor: primaryColor,
                          valueColor: darkText,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                OutlinedButton(
                  onPressed: () => _authRepo.signOut(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryColor,
                    side: BorderSide(color: primaryColor.withOpacity(0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('SIGN OUT OF ACCOUNT'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 8.0, top: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade700,
        ),
      ),
    );
  }

  Widget _buildReadOnlyField(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    IconData? trailingIcon,
    Color? valueColor,
    Color? iconColor,
  }) {
    final Color actualIconColor = iconColor ?? Theme.of(context).primaryColor;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: actualIconColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: valueColor,
                  ),
                ),
              ],
            ),
          ),
          if (trailingIcon != null)
            Icon(trailingIcon, color: Colors.grey[400], size: 20),
        ],
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return "";
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
