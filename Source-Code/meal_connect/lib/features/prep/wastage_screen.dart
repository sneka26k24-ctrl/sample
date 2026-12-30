import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/soft_card.dart';
import '../../state/app_store.dart';

class WastageScreen extends StatefulWidget {
  final AppStore store;

  const WastageScreen({super.key, required this.store});

  @override
  State<WastageScreen> createState() => _WastageScreenState();
}

class _WastageScreenState extends State<WastageScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mealController = TextEditingController();
  final _quantityController = TextEditingController();
  final _reasonController = TextEditingController();
  late final TextEditingController _dateController;

  DateTime _selectedDate = DateTime.now();
  String _selectedUnit = 'portions';

  static const List<String> _units = [
    'portions',
    'plates',
    'kg',
    'g',
    'L',
  ];

  @override
  void initState() {
    super.initState();
    _dateController = TextEditingController(text: _formatDate(_selectedDate));
  }

  @override
  void dispose() {
    _mealController.dispose();
    _quantityController.dispose();
    _reasonController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$d/$m/$y';
  }

  String _formatNum(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(1);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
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

    final qty = double.tryParse(_quantityController.text.trim()) ?? 0;
    widget.store.recordWastage(
      date: _selectedDate,
      mealTitle: _mealController.text,
      leftoverQuantity: qty,
      unit: _selectedUnit,
      reason: _reasonController.text,
    );

    _mealController.clear();
    _quantityController.clear();
    _reasonController.clear();
    setState(() => _selectedUnit = 'portions');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Leftover food record saved.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Wastage Reports'),
      ),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final records = widget.store.wastageRecords;
          final totalLeftover = widget.store.totalLeftoverQuantity;
          final wastageRate = widget.store.wastageRatePercent;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Row(
                children: [
                  Expanded(
                    child: SoftCard(
                      color: AppColors.softOrange,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Leftover',
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.accentOrange,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatNum(totalLeftover),
                            style: textTheme.headlineMedium?.copyWith(
                              color: AppColors.accentOrange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SoftCard(
                      color: AppColors.softGreen,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Wastage Rate',
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.primaryGreen,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_formatNum(wastageRate)}%',
                            style: textTheme.headlineMedium?.copyWith(
                              color: AppColors.primaryGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SoftCard(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Record Leftover Food',
                          style: textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      Text(
                        'Log leftover quantities to improve future meal planning.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _dateController,
                        readOnly: true,
                        onTap: _pickDate,
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _mealController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Meal / Food Item',
                          hintText: 'e.g. Lunch Curry, Rice',
                          prefixIcon: Icon(Icons.dining_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter the meal or food item';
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
                                labelText: 'Leftover Qty',
                                hintText: 'e.g. 6',
                                prefixIcon: Icon(Icons.scale_outlined),
                              ),
                              validator: (value) {
                                final q = double.tryParse(value?.trim() ?? '');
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
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _reasonController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Reason (optional)',
                          hintText: 'e.g. Lower turnout, over-prepared',
                          prefixIcon: Icon(Icons.notes_rounded),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _submit,
                          icon: const Icon(Icons.save_rounded),
                          label: const Text('Save Leftover Record'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text('Wastage Report History', style: textTheme.headlineSmall),
              const SizedBox(height: 12),
              if (records.isEmpty)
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
                          Icons.recycling_rounded,
                          color: AppColors.primaryGreen,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No Wastage Recorded Yet',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Record leftover food above to generate wastage insights.',
                        style: textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                ...records.reversed.map((item) {
                  final date = item['date'] as DateTime?;
                  final reason = '${item['reason'] ?? ''}'.trim();
                  final qty = (item['leftoverQuantity'] as num?)?.toDouble() ?? 0;
                  return SoftCard(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.softOrange,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.recycling_rounded,
                            color: AppColors.accentOrange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item['mealTitle'] ?? ''}',
                                style: textTheme.titleMedium,
                              ),
                              Text(
                                '${_formatNum(qty)} ${item['unit'] ?? ''} • ${date != null ? _formatDate(date) : ''}',
                                style: textTheme.bodyMedium,
                              ),
                              if (reason.isNotEmpty)
                                Text(
                                  reason,
                                  style: textTheme.labelMedium?.copyWith(
                                    color: AppColors.accentOrange,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove record',
                          onPressed: () {
                            widget.store.removeWastage('${item['id']}');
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
      ),
    );
  }
}
