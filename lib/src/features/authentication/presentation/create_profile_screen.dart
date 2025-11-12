// lib/src/features/authentication/presentation/create_profile_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wounded_heroes_app/src/features/authentication/data/auth_repository.dart';
import 'package:wounded_heroes_app/src/features/authentication/data/user_repository.dart';
import 'package:wounded_heroes_app/src/features/authentication/domain/user_model.dart';
import 'package:wounded_heroes_app/src/routing/app_router.dart';

class CreateProfileScreen extends StatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _nameController = TextEditingController();
  final _authRepo = AuthRepository();
  final _userRepo = UserRepository();

  final List<String> _serviceTypes = [
    'Veteran',
    'Emergency Services Personnel',
  ];
  String? _selectedServiceType;

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_nameController.text.isEmpty || _selectedServiceType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final currentUser = _authRepo.currentUser;
      if (currentUser == null) {
        throw Exception('Not logged in.');
      }

      final userProfile = UserProfile(
        uid: currentUser.uid,
        email: currentUser.email!,
        name: _nameController.text.trim(),
        serviceType: _selectedServiceType!,
      );

      await _userRepo.createUserProfile(userProfile);

      if (mounted) {
        context.goNamed(AppRoute.home);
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
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Tell us about you',
                style: Theme.of(context).textTheme.headlineLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16.0),
              Text(
                'Please complete your profile to continue.',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48.0),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              const SizedBox(height: 16.0),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Service Type'),
                initialValue: _selectedServiceType,
                hint: const Text('Select your service type'),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedServiceType = newValue;
                  });
                },
                items: _serviceTypes.map<DropdownMenuItem<String>>((
                  String value,
                ) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24.0),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _saveProfile,
                      child: const Text('SAVE AND CONTINUE'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
