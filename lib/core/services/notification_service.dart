import 'package:flutter/foundation.dart';
import '../config/env.dart';
import '../models/user.dart';
import '../models/task.dart';
import '../models/meetup.dart';
import 'email_service.dart';

/// Unified notification service
/// Handles both email and push notifications
class NotificationService extends ChangeNotifier {
  late final EmailService _emailService;
  bool _isInitialized = false;
  bool _emailEnabled = false;

  NotificationService() {
    _initialize();
  }

  void _initialize() {
    if (Env.sendgridApiKey.isNotEmpty) {
      _emailService = EmailService(Env.sendgridApiKey);
      _emailEnabled = true;
      print('✅ Email notifications enabled');
    } else {
      print('⚠️  Email notifications disabled (no SendGrid key)');
    }
    _isInitialized = true;
  }

  bool get isInitialized => _isInitialized;
  bool get emailEnabled => _emailEnabled;

  /// Schedule task deadline reminder
  /// Call this when task due date is within 24 hours
  Future<bool> scheduleTaskReminder({
    required User user,
    required Task task,
    required String groupName,
  }) async {
    if (!_emailEnabled) {
      print('Email notifications disabled');
      return false;
    }

    try {
      final success = await _emailService.sendTaskDeadlineReminder(
        user: user,
        task: task,
        groupName: groupName,
      );

      if (success) {
        print('✅ Task reminder sent to ${user.email}');
      } else {
        print('❌ Failed to send task reminder');
      }

      return success;
    } catch (e) {
      print('Error sending task reminder: $e');
      return false;
    }
  }

  /// Schedule meetup reminder
  /// Call this 24 hours before meetup
  Future<bool> scheduleMeetupReminder({
    required User user,
    required Meetup meetup,
    required String groupName,
  }) async {
    if (!_emailEnabled) {
      print('Email notifications disabled');
      return false;
    }

    try {
      final success = await _emailService.sendMeetupReminder(
        user: user,
        meetup: meetup,
        groupName: groupName,
      );

      if (success) {
        print('✅ Meetup reminder sent to ${user.email}');
      } else {
        print('❌ Failed to send meetup reminder');
      }

      return success;
    } catch (e) {
      print('Error sending meetup reminder: $e');
      return false;
    }
  }

  /// Send inactivity nudge
  /// Call this when user hasn't been active for 5+ days
  Future<bool> sendInactivityNudge({
    required User user,
    required String groupName,
    required int daysSinceLastActivity,
  }) async {
    if (!_emailEnabled) {
      print('Email notifications disabled');
      return false;
    }

    try {
      final success = await _emailService.sendInactivityNudge(
        user: user,
        groupName: groupName,
        daysSinceLastActivity: daysSinceLastActivity,
      );

      if (success) {
        print('✅ Inactivity nudge sent to ${user.email}');
      } else {
        print('❌ Failed to send inactivity nudge');
      }

      return success;
    } catch (e) {
      print('Error sending inactivity nudge: $e');
      return false;
    }
  }

  /// Send group health alert to leader
  /// Call this when AI detects group health issues
  Future<bool> sendGroupHealthAlert({
    required User leader,
    required String groupName,
    required String healthStatus,
    required String recommendation,
  }) async {
    if (!_emailEnabled) {
      print('Email notifications disabled');
      return false;
    }

    try {
      final success = await _emailService.sendGroupHealthAlert(
        leader: leader,
        groupName: groupName,
        healthStatus: healthStatus,
        recommendation: recommendation,
      );

      if (success) {
        print('✅ Group health alert sent to ${leader.email}');
      } else {
        print('❌ Failed to send group health alert');
      }

      return success;
    } catch (e) {
      print('Error sending group health alert: $e');
      return false;
    }
  }

  /// Batch schedule reminders for all upcoming deadlines
  Future<void> scheduleUpcomingReminders({
    required List<User> users,
    required List<Task> tasks,
    required List<Meetup> meetups,
    required Map<String, String> groupNames,
  }) async {
    final now = DateTime.now();

    // Schedule task reminders (24 hours before due)
    for (final task in tasks) {
      final hoursUntilDue = task.dueDate?.difference(now).inHours ?? -1;
      if (hoursUntilDue <= 24 && hoursUntilDue > 0 && task.assignedTo != null) {
        final user = users.firstWhere(
          (u) => u.id == task.assignedTo,
          orElse: () => users.first,
        );

        await scheduleTaskReminder(
          user: user,
          task: task,
          groupName: groupNames[task.groupId] ?? 'Group',
        );
      }
    }

    // Schedule meetup reminders (24 hours before)
    for (final meetup in meetups) {
      final hoursUntilMeetup = meetup.dateTime.difference(now).inHours;
      if (hoursUntilMeetup <= 24 && hoursUntilMeetup > 0) {
        for (final participantId in meetup.participants) {
          final user = users.firstWhere(
            (u) => u.id == participantId,
            orElse: () => users.first,
          );

          await scheduleMeetupReminder(
            user: user,
            meetup: meetup,
            groupName: groupNames[meetup.groupId] ?? 'Group',
          );
        }
      }
    }

    print('✅ Scheduled reminders processed');
  }
}
