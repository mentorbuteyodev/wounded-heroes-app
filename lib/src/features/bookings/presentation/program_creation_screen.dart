// lib/src/features/bookings/presentation/program_creation_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:wounded_heroes_app/src/features/bookings/data/program_repository.dart';
import 'package:wounded_heroes_app/src/features/bookings/domain/program_model.dart';
import 'package:wounded_heroes_app/src/routing/app_router.dart';

class ProgramCreationScreen extends StatefulWidget {
  final Program? program;
  const ProgramCreationScreen({super.key, this.program});

  @override
  State<ProgramCreationScreen> createState() => _ProgramCreationScreenState();
}

class _ProgramCreationScreenState extends State<ProgramCreationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = ProgramRepository();
  bool _isLoading = false;

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;
  late final TextEditingController _capacityController;
  late final TextEditingController _milestonesController;
  late DateTime _selectedDate;
  String? _selectedCategory;
  String? _selectedAudience;

  final List<String> _categories = ['Wellness', 'Social', 'Skills'];
  final List<String> _audiences = [
    'All Welcome',
    'Veterans Only',
    'Emergency Services Only',
  ];

  @override
  void initState() {
    super.initState();
    _initializeFields(widget.program);
  }

  void _initializeFields(Program? program) {
    final isEditing = program != null;

    _titleController = TextEditingController(
      text: isEditing ? program.title : '',
    );
    _descriptionController = TextEditingController(
      text: isEditing ? program.description : '',
    );
    _locationController = TextEditingController(
      text: isEditing ? program.location : '',
    );
    _capacityController = TextEditingController(
      text: isEditing ? program.capacity.toString() : '',
    );
    _milestonesController = TextEditingController(
      text: isEditing ? program.totalMilestones.toString() : '',
    );

    _selectedDate = isEditing
        ? program.programDate
        : DateTime.now().add(const Duration(days: 7));
    _selectedCategory = isEditing ? program.category : null;
    _selectedAudience = isEditing ? program.targetAudience : null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _capacityController.dispose();
    _milestonesController.dispose();
    super.dispose();
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    _titleController.clear();
    _descriptionController.clear();
    _locationController.clear();
    _capacityController.clear();
    _milestonesController.clear();

    setState(() {
      _selectedDate = DateTime.now().add(const Duration(days: 7));
      _selectedCategory = null;
      _selectedAudience = null;
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final isEditing = widget.program != null;
      final Program programToSave = Program(
        id: isEditing ? widget.program!.id : '',
        title: _titleController.text,
        description: _descriptionController.text,
        location: _locationController.text,
        capacity: int.parse(_capacityController.text),
        totalMilestones: int.parse(_milestonesController.text),
        programDate: _selectedDate,
        category: _selectedCategory!,
        targetAudience: _selectedAudience!,
        attendees: isEditing ? widget.program!.attendees : [],
      );

      try {
        if (isEditing) {
          await _repo.updateProgram(programToSave);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Program updated successfully!')),
          );
          if (mounted) context.goNamed(AppRoute.adminManagePrograms);
        } else {
          await _repo.addProgramFromAdmin(
            title: programToSave.title,
            description: programToSave.description,
            location: programToSave.location,
            capacity: programToSave.capacity,
            totalMilestones: programToSave.totalMilestones,
            programDate: programToSave.programDate,
            category: programToSave.category,
            targetAudience: programToSave.targetAudience,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Program created successfully!')),
          );
          if (mounted) {
            _clearForm();
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Operation failed: $e')));
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.program != null;
    final Color primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Program' : 'Create Program',
          style: const TextStyle(color: Color.fromARGB(255, 13, 109, 16)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: primaryColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          color: primaryColor,
          onPressed: () {
            if (isEditing) {
              context.goNamed(AppRoute.adminManagePrograms);
            } else {
              context.goNamed(AppRoute.admin);
            }
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) => v!.isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
                validator: (v) => v!.isEmpty ? 'Description is required' : null,
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text(
                  'Program Date: ${DateFormat.yMMMMd().format(_selectedDate)}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _selectDate(context),
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: 'Location'),
                validator: (v) => v!.isEmpty ? 'Location is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _capacityController,
                decoration: const InputDecoration(labelText: 'Capacity'),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty || int.tryParse(v) == null
                    ? 'Enter a valid number'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _milestonesController,
                decoration: const InputDecoration(
                  labelText: 'Total Milestones (for Progress Tracking)',
                ),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty || int.tryParse(v) == null
                    ? 'Enter a valid number'
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Category'),
                initialValue: _selectedCategory,
                hint: const Text('Select Program Category'),
                items: _categories
                    .map(
                      (String value) => DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      ),
                    )
                    .toList(),
                onChanged: (String? newValue) =>
                    setState(() => _selectedCategory = newValue),
                validator: (v) => v == null ? 'Category is required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Target Audience'),
                initialValue: _selectedAudience,
                hint: const Text('Select Target Audience'),
                items: _audiences
                    .map(
                      (String value) => DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      ),
                    )
                    .toList(),
                onChanged: (String? newValue) =>
                    setState(() => _selectedAudience = newValue),
                validator: (v) => v == null ? 'Audience is required' : null,
              ),
              const SizedBox(height: 32),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _submit,
                      child: Text(
                        isEditing ? 'SAVE CHANGES' : 'SUBMIT PROGRAM',
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
