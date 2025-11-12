// lib/src/features/progression_tracking/presentation/progression_tracking_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:wounded_heroes_app/src/features/progression_tracking/data/progress_repository.dart';
import 'package:wounded_heroes_app/src/features/progression_tracking/domain/progress_entry_model.dart';

class ProgressionTrackingScreen extends StatefulWidget {
  const ProgressionTrackingScreen({
    super.key,
    required this.programId,
    required this.userId,
    required this.programTitle,
  });

  final String programId;
  final String userId;
  final String programTitle;

  @override
  State<ProgressionTrackingScreen> createState() =>
      _ProgressionTrackingScreenState();
}

class _ProgressionTrackingScreenState extends State<ProgressionTrackingScreen> {
  final _progressRepo = ProgressRepository();

  void _showEntryTypeSelection() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Select Entry Type',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(
                  Icons.check_circle_outline,
                  color: Colors.grey,
                ),
                title: const Text('Add Weekly Check-in'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _showAddCheckInForm();
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.feedback_outlined,
                  color: Colors.grey,
                ),
                title: const Text('Add Post-Program Feedback'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _showAddFeedbackForm();
                },
              ),
              ListTile(
                leading: const Icon(Icons.flag_outlined, color: Colors.grey),
                title: const Text('Log a Milestone'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _showAddMilestoneForm();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddCheckInForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _AddCheckInForm(
        userId: widget.userId,
        programId: widget.programId,
        progressRepo: _progressRepo,
      ),
    );
  }

  void _showAddFeedbackForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _AddFeedbackForm(
        userId: widget.userId,
        programId: widget.programId,
        progressRepo: _progressRepo,
      ),
    );
  }

  void _showAddMilestoneForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _AddMilestoneForm(
        userId: widget.userId,
        programId: widget.programId,
        progressRepo: _progressRepo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          widget.programTitle,
          style: TextStyle(color: Color.fromARGB(255, 13, 109, 16)),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          color: primaryColor,
          onPressed: () => context.pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(20.0),
          child: Text(
            'Your Progress Timeline',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: Colors.grey.shade600),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showEntryTypeSelection,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<ProgressEntry>>(
        stream: _progressRepo.getProgressStream(
          userId: widget.userId,
          programId: widget.programId,
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(
              child: Text('Could not load progress. Please try again later.'),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'No progress entries found.\nTap the + button to add one!',
              ),
            );
          }
          final entries = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(24.0),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              return _TimelineTile(
                entry: entry,
                isFirst: index == 0,
                isLast: index == entries.length - 1,
              );
            },
          );
        },
      ),
    );
  }
}

class _AddCheckInForm extends StatefulWidget {
  const _AddCheckInForm({
    required this.userId,
    required this.programId,
    required this.progressRepo,
  });

  final String userId;
  final String programId;
  final ProgressRepository progressRepo;

  @override
  State<_AddCheckInForm> createState() => _AddCheckInFormState();
}

class _AddCheckInFormState extends State<_AddCheckInForm> {
  final _notesController = TextEditingController();
  double _moodRating = 5;
  bool _isLoading = false;

  Future<void> _submitProgressEntry() async {
    setState(() {
      _isLoading = true;
    });

    final newEntry = ProgressEntry(
      userId: widget.userId,
      programId: widget.programId,
      entryDate: DateTime.now(),
      entryType: 'Weekly Check-in',
      entryData: {
        'moodRating': _moodRating.toInt(),
        'notes': _notesController.text,
      },
    );

    try {
      await widget.progressRepo.addProgressEntry(newEntry);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to save entry: $e')));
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
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Add a Check-in',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          Text(
            'Mood Rating: ${_moodRating.toInt()}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Slider(
            value: _moodRating,
            min: 1,
            max: 10,
            divisions: 9,
            label: _moodRating.toInt().toString(),
            onChanged: (value) {
              setState(() {
                _moodRating = value;
              });
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            decoration: const InputDecoration(labelText: 'Notes (Optional)'),
            textCapitalization: TextCapitalization.sentences,
            maxLines: 3,
          ),
          const SizedBox(height: 24),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: _submitProgressEntry,
                  child: const Text('Save Entry'),
                ),
        ],
      ),
    );
  }
}

class _AddFeedbackForm extends StatefulWidget {
  const _AddFeedbackForm({
    required this.userId,
    required this.programId,
    required this.progressRepo,
  });

  final String userId;
  final String programId;
  final ProgressRepository progressRepo;

  @override
  State<_AddFeedbackForm> createState() => __AddFeedbackFormState();
}

class __AddFeedbackFormState extends State<_AddFeedbackForm> {
  final _feedbackController = TextEditingController();
  double _finalStressLevel = 5;
  bool _isLoading = false;

  Future<void> _submitFeedback() async {
    if (_feedbackController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Feedback cannot be empty.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final newEntry = ProgressEntry(
      userId: widget.userId,
      programId: widget.programId,
      entryDate: DateTime.now(),
      entryType: 'Post-Program Feedback',
      entryData: {
        'finalStressLevel': _finalStressLevel.toInt(),
        'feedback': _feedbackController.text,
      },
    );

    try {
      await widget.progressRepo.addProgressEntry(newEntry);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to save feedback: $e')));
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
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Post-Program Feedback',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          Text(
            'Final Stress Level: ${_finalStressLevel.toInt()}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Slider(
            value: _finalStressLevel,
            min: 1,
            max: 10,
            divisions: 9,
            label: _finalStressLevel.toInt().toString(),
            onChanged: (value) {
              setState(() {
                _finalStressLevel = value;
              });
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _feedbackController,
            decoration: const InputDecoration(labelText: 'Feedback'),
            textCapitalization: TextCapitalization.sentences,
            maxLines: 4,
          ),
          const SizedBox(height: 24),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: _submitFeedback,
                  child: const Text('Save Feedback'),
                ),
        ],
      ),
    );
  }
}

class _AddMilestoneForm extends StatefulWidget {
  const _AddMilestoneForm({
    required this.userId,
    required this.programId,
    required this.progressRepo,
  });

  final String userId;
  final String programId;
  final ProgressRepository progressRepo;

  @override
  State<_AddMilestoneForm> createState() => _AddMilestoneFormState();
}

class _AddMilestoneFormState extends State<_AddMilestoneForm> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isLoading = false;

  Future<void> _submitMilestone() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Milestone title cannot be empty.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final newEntry = ProgressEntry(
      userId: widget.userId,
      programId: widget.programId,
      entryDate: DateTime.now(),
      entryType: 'Milestone Reached',
      entryData: {
        'milestoneTitle': _titleController.text,
        'notes': _notesController.text,
      },
    );

    try {
      await widget.progressRepo.addProgressEntry(newEntry);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to save milestone: $e')));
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
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Log a Milestone',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Milestone Title'),
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            decoration: const InputDecoration(labelText: 'Notes (Optional)'),
            textCapitalization: TextCapitalization.sentences,
            maxLines: 3,
          ),
          const SizedBox(height: 24),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: _submitMilestone,
                  child: const Text('Save Milestone'),
                ),
        ],
      ),
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({
    required this.entry,
    required this.isFirst,
    required this.isLast,
  });
  final ProgressEntry entry;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TimelineGraphic(isFirst: isFirst, isLast: isLast),
          const SizedBox(width: 16),
          Expanded(child: _TimelineEntryCard(entry: entry)),
        ],
      ),
    );
  }
}

class _TimelineGraphic extends StatelessWidget {
  const _TimelineGraphic({required this.isFirst, required this.isLast});
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 2,
          height: 20,
          color: isFirst ? Colors.transparent : Colors.grey.shade300,
        ),
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            shape: BoxShape.circle,
          ),
        ),
        Expanded(
          child: Container(
            width: 2,
            color: isLast ? Colors.transparent : Colors.grey.shade300,
          ),
        ),
      ],
    );
  }
}

class _TimelineEntryCard extends StatelessWidget {
  const _TimelineEntryCard({required this.entry});
  final ProgressEntry entry;

  Widget _buildEntryData(BuildContext context, Map<String, dynamic> data) {
    final List<Widget> children = [];
    data.forEach((key, value) {
      if (value.toString().isNotEmpty) {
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
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              children: [
                TextSpan(
                  text: value.toString(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        );
        children.add(const SizedBox(height: 4));
      }
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  label: Text(entry.entryType),
                  backgroundColor: primaryColor.withOpacity(0.1),
                  labelStyle: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  DateFormat.yMMMd().format(entry.entryDate),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const Divider(height: 24),
            _buildEntryData(context, entry.entryData),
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
