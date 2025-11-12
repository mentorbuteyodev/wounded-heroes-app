// lib/src/features/bookings/presentation/program_list_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:wounded_heroes_app/src/features/bookings/data/program_repository.dart';
import 'package:wounded_heroes_app/src/features/bookings/domain/program_model.dart';
import 'package:wounded_heroes_app/src/routing/app_router.dart';

class ProgramManagementScreen extends StatelessWidget {
  const ProgramManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final programRepo = ProgramRepository();
    final primaryColor = Theme.of(context).colorScheme.primary;
    final tertiaryColor = Colors.grey.shade600;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Programs: Edit/Delete',
          style: TextStyle(color: Color.fromARGB(255, 13, 109, 16)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: primaryColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: primaryColor, size: 20),
          onPressed: () => context.goNamed(AppRoute.admin),
        ),
      ),
      body: StreamBuilder<List<Program>>(
        stream: programRepo.getProgramsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error occurred.',
                style: TextStyle(color: tertiaryColor),
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No programs added.'));
          }

          final programs = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: programs.length,
            itemBuilder: (context, index) {
              final program = programs[index];
              return _ProgramManagementCard(
                program: program,
                programRepo: programRepo,
              );
            },
          );
        },
      ),
    );
  }
}

class _ProgramManagementCard extends StatelessWidget {
  const _ProgramManagementCard({
    required this.program,
    required this.programRepo,
  });

  final Program program;
  final ProgramRepository programRepo;

  void _confirmDelete(BuildContext context) {
    final Color primaryColor = Theme.of(context).colorScheme.primary;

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
                'Are you sure you want to permanently delete the program: ${program.title}? This action cannot be undone.',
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
                        programRepo.deleteProgram(program.id);
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${program.title} deleted.')),
                        );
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
    final bool isFull = program.attendees.length >= program.capacity;
    final Color primaryColor = Theme.of(context).colorScheme.primary;
    final Color dangerColor = Colors.grey.shade800;

    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 8.0,
        ),
        leading: Icon(Icons.event_note, color: primaryColor),
        title: Text(
          program.title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text:
                    'Date: ${DateFormat.yMMMMd().format(program.programDate)}\n',
              ),
              TextSpan(
                text:
                    'Capacity: ${program.attendees.length}/${program.capacity}',
                style: TextStyle(
                  color: isFull ? dangerColor : primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Edit Button
            IconButton(
              icon: Icon(Icons.edit, color: primaryColor),
              onPressed: () => context.goNamed(
                AppRoute.adminEditProgram,
                pathParameters: {'id': program.id},
                extra: program,
              ),
            ),
            // Delete Button
            IconButton(
              icon: Icon(Icons.delete_forever, color: dangerColor),
              onPressed: () => _confirmDelete(context),
            ),
          ],
        ),
      ),
    );
  }
}
