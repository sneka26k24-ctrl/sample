import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/soft_card.dart';
import '../../state/app_store.dart';

class IngredientsScreen extends StatefulWidget {
  final AppStore store;

  const IngredientsScreen({super.key, required this.store});

  @override
  State<IngredientsScreen> createState() => _IngredientsScreenState();
}

class _IngredientsScreenState extends State<IngredientsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();

  String _selectedUnit = 'kg';

  static const List<String> _units = [
    'kg',
    'g',
    'L',
    'ml',
    'pcs',
    'cups',
    'tbsp',
    'tsp',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  String _formatQuantity(dynamic raw) {
    final value = (raw as num?)?.toDouble() ?? 0;
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final quantity = double.tryParse(_quantityController.text.trim()) ?? 0;
    widget.store.addIngredient(
      name: _nameController.text,
      quantity: quantity,
      unit: _selectedUnit,
    );

    _nameController.clear();
    _quantityController.clear();
    setState(() => _selectedUnit = 'kg');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ingredient added successfully.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ingredient Management'),
      ),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final ingredients = widget.store.ingredients;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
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
                              Icons.eco_rounded,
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
                                  'Add Ingredient',
                                  style: textTheme.headlineSmall,
                                ),
                                Text(
                                  'List food items needed for meal prep.',
                                  style: textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Food Item Name',
                          hintText: 'e.g. Rice, Lentils, Tomatoes',
                          prefixIcon: Icon(Icons.kitchen_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a food item name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              controller: _quantityController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Quantity',
                                hintText: 'e.g. 5',
                                prefixIcon: Icon(Icons.scale_outlined),
                              ),
                              validator: (value) {
                                final q =
                                    double.tryParse(value?.trim() ?? '');
                                if (q == null || q <= 0) {
                                  return 'Enter > 0';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<String>(
                              initialValue: _selectedUnit,
                              decoration: const InputDecoration(
                                labelText: 'Unit',
                              ),
                              items: _units
                                  .map(
                                    (u) => DropdownMenuItem(
                                      value: u,
                                      child: Text(u),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _selectedUnit = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _submit,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add Ingredient'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Text('Prep Ingredients', style: textTheme.headlineSmall),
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
                      '${ingredients.length}',
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.accentOrange,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (ingredients.isEmpty)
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
                          Icons.eco_rounded,
                          color: AppColors.primaryGreen,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No Ingredients Added Yet',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'No predefined ingredients exist. Add the food items you need above.',
                        style: textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else ...[
                ...ingredients.reversed.map((item) {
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
                            Icons.eco_rounded,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${item['name'] ?? ''}',
                            style: textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.softOrange,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '${_formatQuantity(item['quantity'])} ${item['unit'] ?? ''}',
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.accentOrange,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove ingredient',
                          onPressed: () {
                            widget.store.removeIngredient('${item['id']}');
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
                const SizedBox(height: 16),
                SoftCard(
                  color: AppColors.softGreen,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.cardWhite,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.checklist_rounded,
                              color: AppColors.primaryGreen,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Generated Ingredient List',
                              style: textTheme.titleMedium?.copyWith(
                                color: AppColors.primaryGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.store.totalRequiredMeals == 0
                            ? 'Showing base quantities. Add planned meals & attendance to auto-scale.'
                            : 'Auto-calculated for ${widget.store.totalRequiredMeals} total meal(s) (${widget.store.mealPlanCount == 0 ? 1 : widget.store.mealPlanCount} plan × ${widget.store.requiredMealsPerSession} attendees).',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      ...widget.store.generatedIngredientList.map(
                        (gen) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_outline_rounded,
                                size: 18,
                                color: AppColors.primaryGreen,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${gen['name'] ?? ''}',
                                  style: textTheme.titleSmall,
                                ),
                              ),
                              Text(
                                '${_formatQuantity(gen['requiredQuantity'])} ${gen['unit'] ?? ''}',
                                style: textTheme.titleSmall?.copyWith(
                                  color: AppColors.accentOrange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
