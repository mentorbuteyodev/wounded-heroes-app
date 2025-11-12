// lib/src/features/authentication/presentation/user_management_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wounded_heroes_app/src/features/authentication/data/user_repository.dart';
import 'package:wounded_heroes_app/src/features/authentication/domain/user_model.dart';
import 'package:wounded_heroes_app/src/routing/app_router.dart';

class UserManagementScreen extends StatelessWidget {
  const UserManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userRepo = UserRepository();
    final Color primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'User Management',
          style: TextStyle(color: Color.fromARGB(255, 13, 109, 16)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: primaryColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          color: primaryColor,
          onPressed: () => context.goNamed(AppRoute.admin),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
            child: Text(
              'Manage user accounts.',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
            ),
          ),

          Expanded(child: _UserList(userRepo: userRepo)),
        ],
      ),
    );
  }
}

class _UserList extends StatelessWidget {
  const _UserList({required this.userRepo});
  final UserRepository userRepo;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<UserProfile>>(
      stream: userRepo.getAllUsersStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'A database error occurred.',
              style: TextStyle(color: Theme.of(context).primaryColor),
            ),
          );
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Text(
              'No user profiles found.',
              style: TextStyle(color: Colors.grey[500]),
            ),
          );
        }

        final users = snapshot.data!;

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            return _UserManagementCard(user: user, userRepo: userRepo);
          },
        );
      },
    );
  }
}

class _UserManagementCard extends StatelessWidget {
  const _UserManagementCard({required this.user, required this.userRepo});

  final UserProfile user;
  final UserRepository userRepo;

  void _confirmDelete(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 10,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.red.shade700,
                    size: 30,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Confirm Deletion',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Are you sure you want to permanently delete the profile for ${user.name}? This action cannot be undone.',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        foregroundColor: Colors.white,
                        elevation: 5,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Deleting profile for ${user.name}...',
                            ),
                          ),
                        );
                        userRepo.deleteUserProfile(user.uid);
                        Navigator.of(context).pop();
                      },
                      child: const Text(
                        'DELETE PERMANENTLY',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color adminColor = primaryColor.withOpacity(0.8);

    Color roleAccent = user.role == 'admin' ? adminColor : primaryColor;

    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 8.0,
        ),
        leading: CircleAvatar(
          backgroundColor: roleAccent.withOpacity(0.1),
          child: Icon(
            user.role == 'admin' ? Icons.security : Icons.person,
            color: roleAccent,
          ),
        ),
        title: Text(
          user.name,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        // FIX APPLIED HERE: Removed Expanded wrapper from the Column
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              user.email,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
            ),
            const SizedBox(height: 2),
            Text(
              user.serviceType,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _UserManagementScreenRoleDropdown(user: user, userRepo: userRepo),

            IconButton(
              icon: Icon(Icons.delete_forever, color: Colors.grey.shade600),
              tooltip: 'Delete User',
              onPressed: () => _confirmDelete(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserManagementScreenRoleDropdown extends StatefulWidget {
  final UserProfile user;
  final UserRepository userRepo;

  const _UserManagementScreenRoleDropdown({
    required this.user,
    required this.userRepo,
  });

  @override
  State<_UserManagementScreenRoleDropdown> createState() =>
      __UserManagementScreenRoleDropdownState();
}

class __UserManagementScreenRoleDropdownState
    extends State<_UserManagementScreenRoleDropdown> {
  final List<String> roles = const ['admin', 'participant'];

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color darkGrey = Colors.grey.shade700;

    return DropdownButton<String>(
      value: widget.user.role,
      items: roles.map((String role) {
        return DropdownMenuItem<String>(
          value: role,
          child: Chip(
            label: Text(role.capitalize()),
            backgroundColor: role == 'admin'
                ? primaryColor.withOpacity(0.1)
                : Colors.grey.shade100,
            labelStyle: TextStyle(
              fontWeight: FontWeight.bold,
              color: role == 'admin' ? primaryColor : darkGrey,
            ),
          ),
        );
      }).toList(),
      onChanged: (String? newRole) async {
        if (newRole != null && newRole != widget.user.role) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Changing ${widget.user.name} to ${newRole.capitalize()}...',
              ),
            ),
          );
          await widget.userRepo.updateUserRole(widget.user.uid, newRole);
        }
      },
      underline: Container(),
      icon: Icon(
        Icons.keyboard_arrow_down,
        size: 20,
        color: Colors.grey.shade600,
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
