import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/meal_connect_logo.dart';
import '../../core/widgets/soft_card.dart';
import '../../state/app_store.dart';
import '../reminders/reminders_screen.dart';
import '../reports/reports_screen.dart';

class SettingsScreen extends StatelessWidget {
  final AppStore store;

  const SettingsScreen({super.key, required this.store});

  static const List<String> _unitSystems = [
    'Metric (kg, g, L, ml)',
    'Imperial (lb, oz, cups)',
    'Count (pcs, plates, portions)',
  ];

  void _showBackupDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Local Backup Summary'),
        content: Text(store.exportBackupSummary()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Backup snapshot prepared successfully.'),
                ),
              );
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _confirmClearData(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Clear All Local Data?'),
        content: const Text(
          'This will permanently remove all registrations, attendance records, meal plans, ingredients, and wastage reports from SQLite storage.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade700,
            ),
            onPressed: () async {
              await store.clearAllData();
              if (!context.mounted) return;
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All local data has been cleared.'),
                ),
              );
            },
            child: const Text('Clear Data'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final totalRecords = store.registrationCount +
            store.attendanceCount +
            store.mealPlanCount +
            store.ingredientCount +
            store.wastageCount;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 108),
          children: [
            Text('Reports & Reminders', style: textTheme.headlineSmall),
            const SizedBox(height: 12),
            SoftCard(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ReportsScreen(store: store),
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
                      Icons.bar_chart_rounded,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kitchen Reports', style: textTheme.titleMedium),
                        Text(
                          'Registrations, attendance, prepared, served & leftover food',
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
                    builder: (_) => RemindersScreen(store: store),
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
                      Icons.notifications_active_rounded,
                      color: AppColors.accentOrange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reminders & Alerts',
                          style: textTheme.titleMedium,
                        ),
                        Text(
                          'Registration deadlines & upcoming prep notifications',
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
            const SizedBox(height: 22),
            Text('Preferences', style: textTheme.headlineSmall),
            const SizedBox(height: 12),
            SoftCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Preferred Measurement Units',
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: store.preferredUnitSystem,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.scale_outlined),
                    ),
                    items: _unitSystems
                        .map(
                          (u) => DropdownMenuItem(value: u, child: Text(u)),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        store.setPreferredUnitSystem(value);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Registration Deadline Alerts',
                      style: textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      'Notify participants before deadlines',
                      style: textTheme.bodyMedium,
                    ),
                    activeThumbColor: AppColors.primaryGreen,
                    value: store.registrationNotificationsEnabled,
                    onChanged: store.setRegistrationNotificationsEnabled,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Prep Schedule Alerts',
                      style: textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      'Notify admins of upcoming meal prep',
                      style: textTheme.bodyMedium,
                    ),
                    activeThumbColor: AppColors.accentOrange,
                    value: store.prepNotificationsEnabled,
                    onChanged: store.setPrepNotificationsEnabled,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text('Backup & Local Data', style: textTheme.headlineSmall),
            const SizedBox(height: 12),
            SoftCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.storage_rounded,
                        color: AppColors.primaryGreen,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'SQLite Database • $totalRecords record(s)',
                          style: textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'All MealConnect data is stored locally on this device.',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showBackupDialog(context),
                          icon: const Icon(Icons.backup_rounded, size: 18),
                          label: const Text('Backup'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.red.shade700,
                          ),
                          onPressed: totalRecords == 0
                              ? null
                              : () => _confirmClearData(context),
                          icon: const Icon(
                            Icons.delete_sweep_rounded,
                            size: 18,
                          ),
                          label: const Text('Clear Data'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text('App Information', style: textTheme.headlineSmall),
            const SizedBox(height: 12),
            SoftCard(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const MealConnectLogo(size: 48),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('MealConnect', style: textTheme.titleMedium),
                        Text('Version 1.0.0', style: textTheme.labelMedium),
                        const SizedBox(height: 2),
                        Text(
                          'Community kitchen meal registration, attendance, and food preparation manager.',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
