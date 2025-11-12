// lib/src/features/bookings/presentation/program_admin_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:async/async.dart';
import 'package:wounded_heroes_app/src/routing/app_router.dart';
import 'package:wounded_heroes_app/src/features/authentication/data/user_repository.dart';
import 'package:wounded_heroes_app/src/features/bookings/data/program_repository.dart';

class ProgramAdminScreen extends StatefulWidget {
  const ProgramAdminScreen({super.key});

  @override
  State<ProgramAdminScreen> createState() => _ProgramAdminScreenState();
}

class _ProgramAdminScreenState extends State<ProgramAdminScreen> {
  late final Stream<List<dynamic>> _statsStream;

  @override
  void initState() {
    super.initState();
    final userRepo = UserRepository();
    final programRepo = ProgramRepository();

    _statsStream = StreamZip([
      userRepo.getTotalParticipantCountStream(),
      programRepo.getTotalBookingCountStream(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).colorScheme.primary;
    final Color accentColor = primaryColor.withOpacity(0.8);
    final Color tertiaryColor = Colors.grey.shade600;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(color: Color.fromARGB(255, 13, 109, 16)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, Admin.',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Centralized management for Wounded Heroes App.',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: tertiaryColor),
            ),
            const SizedBox(height: 32),

            _buildManagementSection(
              context,
              sectionTitle: 'User & Role Management',
              icon: Icons.people_outline,
              iconColor: accentColor,
              actionCard: _buildActionCard(
                context,
                title: 'Manage Users & Roles',
                subtitle: 'View all accounts, edit roles, and delete profiles.',
                icon: Icons.people_outline,
                color: accentColor,
                onPressed: () => context.goNamed(AppRoute.adminManageUsers),
              ),
            ),

            const Divider(height: 48, thickness: 1),

            _buildManagementSection(
              context,
              sectionTitle: 'Program & Content Management',
              icon: Icons.event_note_outlined,
              iconColor: primaryColor,
              actionCard: Column(
                children: [
                  _buildActionCard(
                    context,
                    title: 'Create New Program',
                    subtitle:
                        'Design and publish a new program event or retreat.',
                    icon: Icons.add_circle_outline,
                    color: primaryColor,
                    onPressed: () =>
                        context.goNamed(AppRoute.adminCreateProgram),
                  ),
                  const SizedBox(height: 16),
                  _buildActionCard(
                    context,
                    title: 'Edit/Delete Programs',
                    subtitle:
                        'Modify or remove existing program details, capacity, and schedules.',
                    icon: Icons.edit_calendar,
                    color: accentColor,
                    onPressed: () =>
                        context.goNamed(AppRoute.adminManagePrograms),
                  ),
                ],
              ),
            ),

            const Divider(height: 48, thickness: 1),

            _buildManagementSection(
              context,
              sectionTitle: 'Data & Progress Review',
              icon: Icons.timeline,
              iconColor: accentColor,
              actionCard: _buildActionCard(
                context,
                title: 'Review Progress Entries',
                subtitle:
                    'View, edit, or delete specific check-ins and feedback from participants.',
                icon: Icons.timeline,
                color: accentColor,
                onPressed: () => context.goNamed(AppRoute.adminReviewProgress),
              ),
            ),

            const SizedBox(height: 32),

            Text(
              'Site Overview Stats (Live Data)',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            StreamBuilder<List<dynamic>>(
              stream: _statsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Column(
                    children: [
                      Center(child: CircularProgressIndicator()),
                      SizedBox(height: 16),
                    ],
                  );
                }
                if (snapshot.hasError ||
                    !snapshot.hasData ||
                    snapshot.data!.length < 2) {
                  return Center(
                    child: Text(
                      'Error loading stats.',
                      style: TextStyle(color: accentColor),
                    ),
                  );
                }

                final activeParticipants = snapshot.data![0] as int;
                final totalBookings = snapshot.data![1] as int;

                return Column(
                  children: [
                    _buildStatCard(
                      context,
                      label: 'Total Participants',
                      value: activeParticipants.toString(),
                      icon: Icons.groups_outlined,
                    ),
                    const SizedBox(height: 16),
                    _buildStatCard(
                      context,
                      label: 'Total Booked Programs',
                      value: totalBookings.toString(),
                      icon: Icons.event_available,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManagementSection(
    BuildContext context, {
    required String sectionTitle,
    required IconData icon,
    required Color iconColor,
    required Widget actionCard,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(width: 8),
            Text(
              sectionTitle,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 16),
        actionCard,
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Card(
      elevation: 4,
      shadowColor: color.withOpacity(0.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 30, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: color.withOpacity(0.7),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Theme.of(context).primaryColor, size: 24),
        ),
        title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
        trailing: Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).primaryColor,
          ),
        ),
      ),
    );
  }
}
