// lib/src/features/bookings/presentation/program_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:wounded_heroes_app/src/constants/app_theme.dart';
import 'package:wounded_heroes_app/src/features/authentication/data/auth_repository.dart';
import 'package:wounded_heroes_app/src/features/bookings/data/program_repository.dart';
import 'package:wounded_heroes_app/src/features/bookings/domain/program_model.dart';
import 'package:wounded_heroes_app/src/routing/app_router.dart';

class ProgramDetailScreen extends StatefulWidget {
  const ProgramDetailScreen({super.key, required this.programId});
  final String programId;

  @override
  State<ProgramDetailScreen> createState() => _ProgramDetailScreenState();
}

class _ProgramDetailScreenState extends State<ProgramDetailScreen> {
  final _programRepo = ProgramRepository();
  final _authRepo = AuthRepository();

  bool _isLoading = false;

  Future<void> _handleBooking(Program program) async {
    final userId = _authRepo.currentUser?.uid;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in to book.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final isBooked = program.attendees.contains(userId);
      if (isBooked) {
        await _programRepo.cancelBooking(programId: program.id, userId: userId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Booking successfully cancelled.')),
          );
        }
      } else {
        await _programRepo.bookProgram(programId: program.id, userId: userId);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Successfully booked!')));
        }
      }
      setState(() {});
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
      body: FutureBuilder<Program>(
        future: _programRepo.getProgramById(widget.programId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Text('Error: ${snapshot.error ?? "Program not found."}'),
            );
          }

          final program = snapshot.data!;

          return CustomScrollView(
            slivers: [
              _buildSliverAppBar(context, program),
              _buildSliverBody(context, program),
            ],
          );
        },
      ),
      bottomNavigationBar: FutureBuilder<Program>(
        future: _programRepo.getProgramById(widget.programId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox.shrink();
          final program = snapshot.data!;
          return _buildBookingButton(context, program);
        },
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, Program program) {
    final Color primaryColor = Theme.of(context).primaryColor;

    return SliverAppBar(
      expandedHeight: 250.0,
      pinned: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios),
        color: AppColors.primary,
        onPressed: () {
          context.goNamed(AppRoute.programs);
        },
      ),
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
        centerTitle: true,
        title: Text(
          program.title,
          textAlign: TextAlign.center,
          style: const TextStyle(shadows: [Shadow(blurRadius: 8)]),
        ),
        background: Container(
          decoration: BoxDecoration(color: primaryColor.withOpacity(0.2)),
          child: Icon(
            Icons.health_and_safety_outlined,
            size: 100,
            color: primaryColor,
          ),
        ),
      ),
    );
  }

  Widget _buildSliverBody(BuildContext context, Program program) {
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color darkText = Colors.grey.shade800;

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          _InfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Date',
            value: DateFormat.yMMMMd().format(program.programDate),
          ),
          const Divider(height: 32),
          _InfoRow(
            icon: Icons.location_on_outlined,
            label: 'Location',
            value: program.location,
          ),
          const Divider(height: 32),
          _InfoRow(
            icon: Icons.groups_outlined,
            label: 'Capacity',
            value:
                '${program.attendees.length} / ${program.capacity} spots filled',
          ),
          const Divider(height: 32),
          Card(
            elevation: 0,
            color: primaryColor.withOpacity(0.1),
            child: ListTile(
              leading: Icon(Icons.show_chart, color: primaryColor),
              title: Text(
                'View My Progress',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                context.goNamed(
                  AppRoute.programProgress,
                  pathParameters: {'id': program.id},
                  extra: program,
                );
              },
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'About this program',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(
            program.description,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(height: 1.5, color: darkText),
          ),
        ]),
      ),
    );
  }

  Widget _buildBookingButton(BuildContext context, Program program) {
    final userId = _authRepo.currentUser?.uid;
    final bool isBooked = userId != null && program.attendees.contains(userId);
    final bool isFull = program.attendees.length >= program.capacity;

    String buttonText = 'Book Now';
    Color buttonColor = Theme.of(context).primaryColor;
    VoidCallback? onPressed = () => _handleBooking(program);

    if (isBooked) {
      buttonText = 'Cancel Booking';
      buttonColor = Colors.grey.shade600;
    } else if (isFull && !isBooked) {
      buttonText = 'Program Full';
      onPressed = null;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                foregroundColor: Colors.white,
              ),
              onPressed: onPressed,
              child: Text(buttonText),
            ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.successBackground,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Theme.of(context).primaryColor, size: 28),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 4),
              Text(value, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}
