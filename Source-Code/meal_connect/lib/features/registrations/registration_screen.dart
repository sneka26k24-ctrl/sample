import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/soft_card.dart';
import '../../state/app_store.dart';

class RegistrationScreen extends StatefulWidget {
  final AppStore store;

  const RegistrationScreen({super.key, required this.store});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  final _peopleController = TextEditingController(text: '1');
  final _dateController = TextEditingController();

  DateTime? _selectedDate;

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _peopleController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$d/$m/$y';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.primaryGreen,
                  onPrimary: Colors.white,
                  surface: AppColors.creamBackground,
                ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = _formatDate(picked);
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final people = int.tryParse(_peopleController.text.trim()) ?? 1;
    widget.store.addRegistration(
      name: _nameController.text,
      contactNumber: _contactController.text,
      peopleCount: people,
      mealDate: _selectedDate!,
    );

    _formKey.currentState!.reset();
    _nameController.clear();
    _contactController.clear();
    _peopleController.text = '1';
    _dateController.clear();
    setState(() => _selectedDate = null);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Meal registration saved successfully.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final registrations = widget.store.registrations;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 108),
          children: [
            SoftCard(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.softGreen,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.person_add_alt_1_rounded,
                            color: AppColors.primaryGreen,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Meal Registration',
                                style: textTheme.headlineSmall,
                              ),
                              Text(
                                'Register participants for an upcoming meal.',
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Participant Name',
                        hintText: 'Enter full name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter participant name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _contactController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Contact Number',
                        hintText: 'Enter phone number',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a contact number';
                        }
                        if (value.trim().length < 7) {
                          return 'Enter a valid contact number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _peopleController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Number of People',
                              hintText: 'e.g. 2',
                              prefixIcon: Icon(Icons.groups_outlined),
                            ),
                            validator: (value) {
                              final count = int.tryParse(value?.trim() ?? '');
                              if (count == null || count < 1) {
                                return 'Enter at least 1';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _dateController,
                            readOnly: true,
                            onTap: _pickDate,
                            decoration: const InputDecoration(
                              labelText: 'Preferred Meal Date',
                              hintText: 'Select date',
                              prefixIcon: Icon(Icons.calendar_today_outlined),
                            ),
                            validator: (value) {
                              if (_selectedDate == null) {
                                return 'Select a date';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _submit,
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Submit Registration'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Text('Saved Registrations', style: textTheme.headlineSmall),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softOrange,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${registrations.length}',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.accentOrange,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (registrations.isEmpty)
              SoftCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 28,
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        color: AppColors.softGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.how_to_reg_rounded,
                        color: AppColors.primaryGreen,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No Registrations Yet',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Fill out the form above to add your first participant.',
                      style: textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ...registrations.reversed.map((entry) {
                final date = entry['mealDate'] as DateTime?;
                final dateLabel = date != null ? _formatDate(date) : '';
                return SoftCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.softGreen,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${entry['name'] ?? ''}',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${entry['contactNumber'] ?? ''} • ${entry['peopleCount'] ?? 1} people',
                              style: textTheme.bodyMedium,
                            ),
                            if (dateLabel.isNotEmpty)
                              Text(
                                'Meal Date: $dateLabel',
                                style: textTheme.labelMedium?.copyWith(
                                  color: AppColors.accentOrange,
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove registration',
                        onPressed: () {
                          widget.store.removeRegistration('${entry['id']}');
                        },
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}
