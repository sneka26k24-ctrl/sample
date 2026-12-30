import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/soft_card.dart';
import '../../state/app_store.dart';

class AttendanceScreen extends StatefulWidget {
  final AppStore store;

  const AttendanceScreen({super.key, required this.store});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _countController = TextEditingController();
  final _noteController = TextEditingController();
  late final TextEditingController _dateController;

  DateTime _selectedDate = DateTime.now();
  bool _mealsServed = true;
  int _historyView = 0; // 0 = Daily, 1 = Weekly, 2 = Monthly

  @override
  void initState() {
    super.initState();
    _dateController = TextEditingController(text: _formatDate(_selectedDate));
  }

  @override
  void dispose() {
    _countController.dispose();
    _noteController.dispose();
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

    final actual = int.tryParse(_countController.text.trim()) ?? 0;
    widget.store.recordAttendance(
      date: _selectedDate,
      actualCount: actual,
      note: _noteController.text,
      served: _mealsServed,
    );

    _countController.clear();
    _noteController.clear();
    setState(() => _mealsServed = true);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Daily attendance recorded.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Attendance'),
      ),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final records = widget.store.attendanceRecords;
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
                            'Expected',
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.accentOrange,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${widget.store.expectedAttendance}',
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
                            'Actual Attending',
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.primaryGreen,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${widget.store.totalActualAttendance}',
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
              const SizedBox(height: 12),
              SoftCard(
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
                        Icons.auto_graph_rounded,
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
                            'Estimated Attendees: ${widget.store.expectedAttendance}',
                            style: textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.store.estimationBasis,
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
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
                      Text('Record Attendance', style: textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      Text(
                        'Log the actual number of people who attended.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _dateController,
                              readOnly: true,
                              onTap: _pickDate,
                              decoration: const InputDecoration(
                                labelText: 'Date',
                                prefixIcon:
                                    Icon(Icons.calendar_today_outlined),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _countController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: const InputDecoration(
                                labelText: 'People Attending',
                                hintText: 'e.g. 42',
                                prefixIcon: Icon(Icons.groups_outlined),
                              ),
                              validator: (value) {
                                final n = int.tryParse(value?.trim() ?? '');
                                if (n == null || n < 0) {
                                  return 'Enter valid count';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _noteController,
                        decoration: const InputDecoration(
                          labelText: 'Session Note (optional)',
                          hintText: 'e.g. Lunch service',
                          prefixIcon: Icon(Icons.notes_rounded),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Meals Served',
                          style: textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          'Include this count in total meals served',
                          style: textTheme.bodyMedium,
                        ),
                        activeThumbColor: AppColors.primaryGreen,
                        value: _mealsServed,
                        onChanged: (value) {
                          setState(() => _mealsServed = value);
                        },
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _submit,
                          icon: const Icon(Icons.fact_check_rounded),
                          label: const Text('Save Attendance'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text('Attendance History', style: textTheme.headlineSmall),
              const SizedBox(height: 12),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment<int>(value: 0, label: Text('Daily')),
                  ButtonSegment<int>(value: 1, label: Text('Weekly')),
                  ButtonSegment<int>(value: 2, label: Text('Monthly')),
                ],
                selected: {_historyView},
                onSelectionChanged: (selection) {
                  setState(() => _historyView = selection.first);
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return AppColors.softGreen;
                    }
                    return AppColors.cardWhite;
                  }),
                  foregroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return AppColors.primaryGreen;
                    }
                    return AppColors.textSecondary;
                  }),
                ),
              ),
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
                          color: AppColors.softOrange,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.event_available_rounded,
                          color: AppColors.accentOrange,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No Attendance Recorded Yet',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Use the form above to record daily attendance.',
                        style: textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else if (_historyView == 0)
                ..._buildDailyList(records, textTheme)
              else if (_historyView == 1)
                ..._buildGroupedList(
                  records: records,
                  textTheme: textTheme,
                  isMonthly: false,
                )
              else
                ..._buildGroupedList(
                  records: records,
                  textTheme: textTheme,
                  isMonthly: true,
                ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildDailyList(
    List<Map<String, dynamic>> records,
    TextTheme textTheme,
  ) {
    final sorted = List<Map<String, dynamic>>.from(records)
      ..sort((a, b) {
        final da = a['date'] as DateTime? ?? DateTime(2000);
        final db = b['date'] as DateTime? ?? DateTime(2000);
        return db.compareTo(da);
      });

    return sorted.map((item) {
      final date = item['date'] as DateTime?;
      final served = item['served'] == true;
      final note = '${item['note'] ?? ''}'.trim();
      return SoftCard(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: served ? AppColors.softGreen : AppColors.softOrange,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                served ? Icons.check_circle_rounded : Icons.pending_rounded,
                color: served ? AppColors.primaryGreen : AppColors.accentOrange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item['actualCount'] ?? 0} people attended',
                    style: textTheme.titleMedium,
                  ),
                  Text(
                    date != null ? _formatDate(date) : '',
                    style: textTheme.bodyMedium,
                  ),
                  if (note.isNotEmpty)
                    Text(
                      note,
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
                widget.store.removeAttendance('${item['id']}');
              },
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildGroupedList({
    required List<Map<String, dynamic>> records,
    required TextTheme textTheme,
    required bool isMonthly,
  }) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final Map<String, Map<String, dynamic>> groups = {};
    for (final item in records) {
      final date = item['date'] as DateTime?;
      if (date == null) continue;

      final DateTime sortKey;
      final String label;
      if (isMonthly) {
        sortKey = DateTime(date.year, date.month);
        label = '${months[date.month - 1]} ${date.year}';
      } else {
        final weekStart = date.subtract(Duration(days: date.weekday - 1));
        final startNormalized =
            DateTime(weekStart.year, weekStart.month, weekStart.day);
        final weekEnd = startNormalized.add(const Duration(days: 6));
        sortKey = startNormalized;
        label = '${_formatDate(startNormalized)} – ${_formatDate(weekEnd)}';
      }

      final key = '${sortKey.year}-${sortKey.month}-${sortKey.day}';
      final current = groups[key] ??
          {
            'label': label,
            'sortKey': sortKey,
            'totalAttending': 0,
            'totalServed': 0,
            'sessions': 0,
          };
      final count = (item['actualCount'] as int?) ?? 0;
      current['totalAttending'] = (current['totalAttending'] as int) + count;
      if (item['served'] == true) {
        current['totalServed'] = (current['totalServed'] as int) + count;
      }
      current['sessions'] = (current['sessions'] as int) + 1;
      groups[key] = current;
    }

    final sortedGroups = groups.values.toList()
      ..sort((a, b) =>
          (b['sortKey'] as DateTime).compareTo(a['sortKey'] as DateTime));

    return sortedGroups.map((group) {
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
              child: Icon(
                isMonthly ? Icons.calendar_month_rounded : Icons.date_range_rounded,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${group['label']}', style: textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    '${group['sessions']} session(s) • ${group['totalServed']} served',
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${group['totalAttending']}',
                  style: textTheme.headlineSmall?.copyWith(
                    color: AppColors.accentOrange,
                  ),
                ),
                Text('attending', style: textTheme.labelMedium),
              ],
            ),
          ],
        ),
      );
    }).toList();
  }
}
