import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/soft_card.dart';
import '../../state/app_store.dart';
import 'ingredients_screen.dart';
import 'wastage_screen.dart';

class MealsScreen extends StatefulWidget {
  final AppStore store;

  const MealsScreen({super.key, required this.store});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _detailsController = TextEditingController();
  final _dateController = TextEditingController();

  String _selectedMealType = 'Breakfast';
  String _filterType = 'All';
  DateTime? _selectedDate;

  static const List<String> _mealTypes = ['Breakfast', 'Lunch', 'Dinner'];
  static const List<String> _filterTypes = [
    'All',
    'Breakfast',
    'Lunch',
    'Dinner',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _detailsController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$d/$m/$y';
  }

  IconData _mealIcon(String mealType) {
    switch (mealType) {
      case 'Breakfast':
        return Icons.free_breakfast_rounded;
      case 'Lunch':
        return Icons.lunch_dining_rounded;
      case 'Dinner':
        return Icons.dinner_dining_rounded;
      default:
        return Icons.restaurant_menu_rounded;
    }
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

    widget.store.addMealPlan(
      mealType: _selectedMealType,
      date: _selectedDate!,
      title: _titleController.text,
      details: _detailsController.text,
    );

    _formKey.currentState!.reset();
    _titleController.clear();
    _detailsController.clear();
    _dateController.clear();
    setState(() {
      _selectedDate = null;
      _selectedMealType = 'Breakfast';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Meal plan created successfully.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final allPlans = widget.store.mealPlans;
        final filteredPlans = _filterType == 'All'
            ? allPlans
            : allPlans.where((p) => p['mealType'] == _filterType).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 108),
          children: [
            SoftCard(
              color: AppColors.softGreen,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.calculate_rounded,
                          color: AppColors.primaryGreen,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Required Meals (Auto)',
                        style: textTheme.titleMedium?.copyWith(
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${widget.store.requiredMealsPerSession}',
                              style: textTheme.headlineMedium?.copyWith(
                                color: AppColors.primaryGreen,
                              ),
                            ),
                            Text(
                              'Per Session',
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${widget.store.totalRequiredMeals}',
                              style: textTheme.headlineMedium?.copyWith(
                                color: AppColors.accentOrange,
                              ),
                            ),
                            Text(
                              'Total Planned',
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.store.requiredMealsBasis,
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SoftCard(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => IngredientsScreen(store: widget.store),
                  ),
                );
              },
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.softOrange,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.eco_rounded,
                      color: AppColors.accentOrange,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Manage Ingredients',
                          style: textTheme.titleMedium,
                        ),
                        Text(
                          '${widget.store.ingredientCount} food item(s) added',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SoftCard(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => WastageScreen(store: widget.store),
                  ),
                );
              },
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
                      Icons.recycling_rounded,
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
                          'Food Wastage Reports',
                          style: textTheme.titleMedium,
                        ),
                        Text(
                          '${widget.store.wastageCount} leftover record(s)',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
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
                            color: AppColors.softOrange,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.restaurant_menu_rounded,
                            color: AppColors.accentOrange,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Create Meal Plan',
                                style: textTheme.headlineSmall,
                              ),
                              Text(
                                'Schedule breakfast, lunch, or dinner.',
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 8,
                      children: _mealTypes.map((type) {
                        final selected = _selectedMealType == type;
                        return ChoiceChip(
                          label: Text(type),
                          selected: selected,
                          selectedColor: AppColors.softGreen,
                          labelStyle: TextStyle(
                            color: selected
                                ? AppColors.primaryGreen
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                          avatar: Icon(
                            _mealIcon(type),
                            size: 18,
                            color: selected
                                ? AppColors.primaryGreen
                                : AppColors.textSecondary,
                          ),
                          onSelected: (_) {
                            setState(() => _selectedMealType = type);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _dateController,
                      readOnly: true,
                      onTap: _pickDate,
                      decoration: const InputDecoration(
                        labelText: 'Scheduled Date',
                        hintText: 'Select meal date',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      validator: (_) {
                        if (_selectedDate == null) {
                          return 'Please select a scheduled date';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _titleController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Meal Title',
                        hintText: 'Enter menu or dish name',
                        prefixIcon: Icon(Icons.dining_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a meal title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _detailsController,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Food Details',
                        hintText: 'Describe items, sides, or dietary notes',
                        alignLabelWithHint: true,
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(bottom: 40),
                          child: Icon(Icons.description_outlined),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter food details';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _submit,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Save Meal Plan'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Text('Scheduled Meal Plans', style: textTheme.headlineSmall),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softGreen,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${allPlans.length}',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filterTypes.map((type) {
                  final selected = _filterType == type;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(type),
                      selected: selected,
                      selectedColor: AppColors.softOrange,
                      labelStyle: TextStyle(
                        color: selected
                            ? AppColors.accentOrange
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) {
                        setState(() => _filterType = type);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            if (filteredPlans.isEmpty)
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
                        color: AppColors.softOrange,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.restaurant_menu_rounded,
                        color: AppColors.accentOrange,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      allPlans.isEmpty
                          ? 'No Meal Plans Yet'
                          : 'No $_filterType Plans',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Create a plan above for breakfast, lunch, or dinner.',
                      style: textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ...filteredPlans.reversed.map((plan) {
                final type = '${plan['mealType'] ?? 'Meal'}';
                final date = plan['date'] as DateTime?;
                final isOrange = type == 'Lunch';
                return SoftCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isOrange
                              ? AppColors.softOrange
                              : AppColors.softGreen,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          _mealIcon(type),
                          color: isOrange
                              ? AppColors.accentOrange
                              : AppColors.primaryGreen,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isOrange
                                        ? AppColors.softOrange
                                        : AppColors.softGreen,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    type,
                                    style: textTheme.labelMedium?.copyWith(
                                      color: isOrange
                                          ? AppColors.accentOrange
                                          : AppColors.primaryGreen,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (date != null)
                                  Text(
                                    _formatDate(date),
                                    style: textTheme.bodyMedium,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${plan['title'] ?? ''}',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${plan['details'] ?? ''}',
                              style: textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.creamSurface,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Status: ${plan['prepStatus'] ?? 'Planned'}',
                                    style: textTheme.labelMedium,
                                  ),
                                ),
                                Text(
                                  'Prepared: ${plan['preparedQuantity'] ?? 0}',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: AppColors.primaryGreen,
                                  ),
                                ),
                                Text(
                                  'Served: ${plan['servedQuantity'] ?? 0}',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: AppColors.accentOrange,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 32),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: () => _showPrepSheet(context, plan),
                              icon: const Icon(
                                Icons.edit_note_rounded,
                                size: 18,
                              ),
                              label: const Text('Update Prep'),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Delete meal plan',
                        onPressed: () {
                          widget.store.removeMealPlan('${plan['id']}');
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

  void _showPrepSheet(BuildContext context, Map<String, dynamic> plan) {
    final textTheme = Theme.of(context).textTheme;
    final statuses = ['Planned', 'In Progress', 'Ready', 'Served'];
    String selectedStatus = '${plan['prepStatus'] ?? 'Planned'}';
    final preparedController = TextEditingController(
      text: '${plan['preparedQuantity'] ?? 0}',
    );
    final servedController = TextEditingController(
      text: '${plan['servedQuantity'] ?? 0}',
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.creamBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  14,
                  20,
                  24 + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.borderSubtle,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Update Prep: ${plan['title'] ?? ''}',
                      style: textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 14),
                    Text('Preparation Status', style: textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: statuses.map((status) {
                        final selected = selectedStatus == status;
                        return ChoiceChip(
                          label: Text(status),
                          selected: selected,
                          selectedColor: AppColors.softGreen,
                          labelStyle: TextStyle(
                            color: selected
                                ? AppColors.primaryGreen
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) {
                            setModalState(() => selectedStatus = status);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: preparedController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Prepared Qty',
                              prefixIcon: Icon(Icons.soup_kitchen_outlined),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: servedController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Meals Served',
                              prefixIcon: Icon(Icons.room_service_outlined),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          final prepared =
                              int.tryParse(preparedController.text.trim()) ?? 0;
                          final served =
                              int.tryParse(servedController.text.trim()) ?? 0;
                          widget.store.updateMealPrep(
                            id: '${plan['id']}',
                            prepStatus: selectedStatus,
                            preparedQuantity: prepared < 0 ? 0 : prepared,
                            servedQuantity: served < 0 ? 0 : served,
                          );
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Meal preparation updated.'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.save_rounded),
                        label: const Text('Save Progress'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
