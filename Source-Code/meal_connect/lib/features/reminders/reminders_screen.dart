import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/soft_card.dart';
import '../../services/notification_service.dart';
import '../../state/app_store.dart';

class RemindersScreen extends StatefulWidget {
  final AppStore store;

  const RemindersScreen({super.key, required this.store});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  final NotificationService _notificationService = const NotificationService();

  bool _participantRemindersEnabled = true;
  bool _adminAlertsEnabled = true;
  DateTime _deadlineDate = DateTime.now().add(const Duration(days: 1));

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$d/$m/$y';
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadlineDate,
      firstDate: now,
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
      setState(() => _deadlineDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminders & Alerts'),
      ),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final upcomingPlans = widget.store.mealPlans;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              // Participant Registration Reminders
              SoftCard(
                padding: const EdgeInsets.all(20),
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
                            Icons.notifications_active_rounded,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Participant Reminders',
                                style: textTheme.headlineSmall,
                              ),
                              Text(
                                'Remind guests before meal registration closes.',
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Enable Deadline Reminders',
                        style: textTheme.titleSmall,
                      ),
                      activeThumbColor: AppColors.primaryGreen,
                      value: _participantRemindersEnabled,
                      onChanged: (value) {
                        setState(() => _participantRemindersEnabled = value);
                      },
                    ),
                    const SizedBox(height: 8),
                    SoftCard(
                      color: AppColors.creamBackground,
                      onTap: _pickDeadline,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            color: AppColors.primaryGreen,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Registration Deadline: ${_formatDate(_deadlineDate)}',
                              style: textTheme.titleSmall,
                            ),
                          ),
                          const Icon(
                            Icons.edit_outlined,
                            color: AppColors.textSecondary,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _participantRemindersEnabled
                            ? () {
                                _notificationService.sendParticipantReminder(
                                  context,
                                  deadlineLabel: _formatDate(_deadlineDate),
                                  participantCount:
                                      widget.store.registrationCount,
                                );
                              }
                            : null,
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: const Text('Send Participant Reminder'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              // Kitchen Admin Preparation Schedule Alerts
              SoftCard(
                padding: const EdgeInsets.all(20),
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
                            Icons.soup_kitchen_rounded,
                            color: AppColors.accentOrange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Admin Prep Alerts',
                                style: textTheme.headlineSmall,
                              ),
                              Text(
                                'Notify kitchen admins of upcoming meal prep.',
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Enable Prep Schedule Alerts',
                        style: textTheme.titleSmall,
                      ),
                      activeThumbColor: AppColors.accentOrange,
                      value: _adminAlertsEnabled,
                      onChanged: (value) {
                        setState(() => _adminAlertsEnabled = value);
                      },
                    ),
                    const SizedBox(height: 8),
                    if (upcomingPlans.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.creamBackground,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'No upcoming meal plans scheduled yet.',
                          style: textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      ...upcomingPlans.take(3).map((plan) {
                        final date = plan['date'] as DateTime?;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.schedule_rounded,
                                size: 18,
                                color: AppColors.accentOrange,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${plan['mealType']}: ${plan['title']}',
                                  style: textTheme.titleSmall,
                                ),
                              ),
                              if (date != null)
                                Text(
                                  _formatDate(date),
                                  style: textTheme.bodyMedium,
                                ),
                            ],
                          ),
                        );
                      }),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _adminAlertsEnabled
                            ? () {
                                _notificationService.sendAdminPrepAlert(
                                  context,
                                  upcomingMealCount: upcomingPlans.length,
                                );
                              }
                            : null,
                        icon: const Icon(Icons.campaign_rounded, size: 18),
                        label: const Text('Notify Kitchen Admins'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
