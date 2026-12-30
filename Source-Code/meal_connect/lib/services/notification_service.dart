import 'package:flutter/material.dart';

/// In-app notification helper for participant registration reminders
/// and kitchen administrator meal preparation alerts.
class NotificationService {
  const NotificationService();

  void sendParticipantReminder(
    BuildContext context, {
    required String deadlineLabel,
    required int participantCount,
  }) {
    final target = participantCount == 0
        ? 'participants'
        : '$participantCount registered participant(s)';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reminder sent to $target: registration deadline is $deadlineLabel.',
        ),
      ),
    );
  }

  void sendAdminPrepAlert(
    BuildContext context, {
    required int upcomingMealCount,
  }) {
    final message = upcomingMealCount == 0
        ? 'Kitchen admins notified: no upcoming meal plans scheduled yet.'
        : 'Kitchen admins notified about $upcomingMealCount upcoming meal prep schedule(s).';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
