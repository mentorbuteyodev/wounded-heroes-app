// lib/src/features/progression_tracking/presentation/progress_review_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:wounded_heroes_app/src/routing/app_router.dart';
import 'package:wounded_heroes_app/src/features/progression_tracking/data/progress_repository.dart';
import 'package:wounded_heroes_app/src/features/progression_tracking/domain/progress_entry_model.dart';
import 'package:wounded_heroes_app/src/features/authentication/data/user_repository.dart';
import 'package:wounded_heroes_app/src/features/authentication/domain/user_model.dart';

class ProgressReviewScreen extends StatelessWidget {
  const ProgressReviewScreen({super.key});

  void _showEditForm(
    BuildContext context,
    ProgressEntry entry,
    ProgressRepository repo,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (ctx) => Padding(
        padding: MediaQuery.of(ctx).viewInsets,
        child: _ProgressEditForm(entry: entry, progressRepo: repo),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progressRepo = ProgressRepository();
    final Color primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Progress: Edit/Delete Progress',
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
      body: StreamBuilder<List<ProgressEntry>>(
        stream: progressRepo.getAllProgressEntriesStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error fetching users: ${snapshot.error}',
                style: TextStyle(color: primaryColor),
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('No progress entries found in the system.'),
            );
          }

          final entries = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              return _ProgressReviewCard(
                entry: entry,
                progressRepo: progressRepo,
                onEdit: () => _showEditForm(context, entry, progressRepo),
              );
            },
          );
        },
      ),
    );
  }
}

class _ProgressReviewCard extends StatelessWidget {
  const _ProgressReviewCard({
    required this.entry,
    required this.progressRepo,
    required this.onEdit,
  });

  final ProgressEntry entry;
  final ProgressRepository progressRepo;
  final VoidCallback onEdit;

  Widget _buildEntryDataSummary(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    final List<Widget> children = [];

    entry.entryData.forEach((key, value) {
      final title = key
          .replaceAllMapped(
            RegExp(r'(?=[A-Z])'),
            (match) => ' ${match.group(0)}',
          )
          .capitalize();

      children.add(
        Text.rich(
          TextSpan(
            text: '$title: ',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
            children: [
              TextSpan(
                text: value.toString(),
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700),
              ),
            ],
          ),
        ),
      );
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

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
                'Are you sure you want to permanently delete this ${entry.entryType} entry made on ${DateFormat.yMMMd().format(entry.entryDate)}? This action cannot be undone.',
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
                        progressRepo.deleteProgressEntry(entry.id!);
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${entry.entryType} entry deleted.'),
                          ),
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
    final userRepo = UserRepository();
    final Color primaryColor = Theme.of(context).primaryColor;

    return FutureBuilder<UserProfile?>(
      future: userRepo.getUserProfile(entry.userId),
      builder: (context, userSnapshot) {
        final userName = userSnapshot.data?.name ?? 'Unknown User';

        return Card(
          margin: const EdgeInsets.only(bottom: 12.0),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16.0),
            leading: Icon(
              entry.entryType.contains('Check-in')
                  ? Icons.check_circle_outline
                  : Icons.flag_outlined,
              color: primaryColor,
            ),
            title: Text(
              '${entry.entryType} by $userName',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  'Date: ${DateFormat.yMMMd().add_jm().format(entry.entryDate)}',
                ),
                const SizedBox(height: 8),
                _buildEntryDataSummary(context),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.edit, color: primaryColor),
                  tooltip: 'Edit Entry',
                  onPressed: onEdit,
                ),
                IconButton(
                  icon: Icon(Icons.delete_forever, color: Colors.grey.shade600),
                  tooltip: 'Delete Entry',
                  onPressed: () => _confirmDelete(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProgressEditForm extends StatefulWidget {
  final ProgressEntry entry;
  final ProgressRepository progressRepo;

  const _ProgressEditForm({required this.entry, required this.progressRepo});

  @override
  State<_ProgressEditForm> createState() => __ProgressEditFormState();
}

class __ProgressEditFormState extends State<_ProgressEditForm> {
  late Map<String, TextEditingController> _controllers;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controllers = {};
    widget.entry.entryData.forEach((key, value) {
      _controllers[key] = TextEditingController(text: value.toString());
    });
  }

  @override
  void dispose() {
    _controllers.forEach((key, controller) => controller.dispose());
    super.dispose();
  }

  Future<void> _saveChanges() async {
    setState(() {
      _isLoading = true;
    });

    final updatedEntryData = <String, dynamic>{};
    for (var key in widget.entry.entryData.keys) {
      final value = _controllers[key]!.text;
      if (int.tryParse(value) != null) {
        updatedEntryData[key] = int.parse(value);
      } else if (double.tryParse(value) != null) {
        updatedEntryData[key] = double.parse(value);
      } else {
        updatedEntryData[key] = value;
      }
    }

    final updatedEntry = ProgressEntry(
      id: widget.entry.id,
      userId: widget.entry.userId,
      programId: widget.entry.programId,
      entryDate: widget.entry.entryDate,
      entryType: widget.entry.entryType,
      entryData: updatedEntryData,
    );

    try {
      await widget.progressRepo.updateProgressEntry(updatedEntry);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Progress entry updated!')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to update entry: $e')));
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

    final List<Widget> fields = widget.entry.entryData.keys.map((key) {
      final title = key
          .replaceAllMapped(
            RegExp(r'(?=[A-Z])'),
            (match) => ' ${match.group(0)}',
          )
          .capitalize();
      final controller = _controllers[key]!;
      final isMultiLine =
          key.toLowerCase().contains('notes') ||
          key.toLowerCase().contains('feedback');

      return Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: TextFormField(
          controller: controller,
          decoration: InputDecoration(
            labelText: title,
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: primaryColor, width: 2.0),
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
          keyboardType:
              (key.toLowerCase().contains('rating') ||
                  key.toLowerCase().contains('level'))
              ? TextInputType.number
              : TextInputType.text,
          maxLines: isMultiLine ? 4 : 1,
        ),
      );
    }).toList();

    return Container(
      padding: const EdgeInsets.all(24.0),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Edit ${widget.entry.entryType}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: Colors.grey),
                  label: const Text(
                    'Close',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Entry ID: ${widget.entry.id}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey[500]),
            ),
            const Divider(height: 30, thickness: 1),

            ...fields,

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _saveChanges,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14.0),
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('SAVE CHANGES'),
                    ),
            ),
          ],
        ),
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
