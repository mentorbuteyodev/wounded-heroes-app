// lib/src/features/bookings/presentation/program_list_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:wounded_heroes_app/src/features/authentication/data/auth_repository.dart';
import 'package:wounded_heroes_app/src/features/authentication/data/user_repository.dart';
import 'package:wounded_heroes_app/src/features/authentication/domain/user_model.dart';
import 'package:wounded_heroes_app/src/features/bookings/data/program_repository.dart';
import 'package:wounded_heroes_app/src/features/bookings/domain/program_model.dart';
import 'package:wounded_heroes_app/src/routing/app_router.dart';

class ProgramListScreen extends StatefulWidget {
  const ProgramListScreen({super.key});

  @override
  State<ProgramListScreen> createState() => _ProgramListScreenState();
}

class _ProgramListScreenState extends State<ProgramListScreen> {
  final _programRepo = ProgramRepository();
  final _authRepo = AuthRepository();
  final _userRepo = UserRepository();

  late final Future<UserProfile?> _userProfileFuture;

  @override
  void initState() {
    super.initState();
    _userProfileFuture = _userRepo.getUserProfile(_authRepo.currentUser!.uid);
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color inactiveColor = Colors.grey.shade600;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Programs',
            style: TextStyle(color: Color.fromARGB(255, 13, 109, 16)),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: primaryColor,
          bottom: TabBar(
            labelColor: primaryColor,
            indicatorColor: primaryColor,
            labelStyle: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            unselectedLabelColor: inactiveColor,
            unselectedLabelStyle: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            tabs: const [
              Tab(text: 'Available'),
              Tab(text: 'My Bookings'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildAvailableProgramsTab(),
            _buildProgramList(
              stream: _programRepo.getMyBookingsStream(
                _authRepo.currentUser!.uid,
              ),
              emptyMessage: 'You have not booked any programs yet.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailableProgramsTab() {
    return FutureBuilder<UserProfile?>(
      future: _userProfileFuture,
      builder: (context, userSnapshot) {
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (userSnapshot.hasError || !userSnapshot.hasData) {
          return const Center(child: Text('Could not load user profile.'));
        }
        final userProfile = userSnapshot.data!;
        return _buildProgramList(
          stream: _programRepo.getAvailableProgramsStream(
            userProfile.serviceType,
          ),
          emptyMessage: 'No programs available for you at this time.',
        );
      },
    );
  }

  Widget _buildProgramList({
    required Stream<List<Program>> stream,
    required String emptyMessage,
  }) {
    return StreamBuilder<List<Program>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text(emptyMessage));
        }
        final programs = snapshot.data!;
        return ListView.separated(
          padding: const EdgeInsets.all(16.0),
          itemCount: programs.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final program = programs[index];
            return _ProgramCard(program: program);
          },
        );
      },
    );
  }
}

class _ProgramCard extends StatelessWidget {
  const _ProgramCard({required this.program});
  final Program program;

  IconData _getIconForCategory(String category) {
    switch (category) {
      case 'Wellness':
        return Icons.spa_outlined;
      case 'Social':
        return Icons.groups_2_outlined;
      case 'Skills':
        return Icons.school_outlined;
      default:
        return Icons.health_and_safety_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final IconData categoryIcon = _getIconForCategory(program.category);

    return Card(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          context.goNamed(
            AppRoute.programDetail,
            pathParameters: {'id': program.id},
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
              ),
              child: Icon(
                categoryIcon,
                size: 60,
                color: Theme.of(context).primaryColor,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    program.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    program.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    text: DateFormat.yMMMMd().format(program.programDate),
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    text: program.location,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    context.goNamed(
                      AppRoute.programDetail,
                      pathParameters: {'id': program.id},
                    );
                  },
                  child: const Text('View Details'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Theme.of(context).primaryColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ],
    );
  }
}
