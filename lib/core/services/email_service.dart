import 'package:dio/dio.dart';
import '../models/user.dart';
import '../models/task.dart';
import '../models/meetup.dart';

/// Email notification service using SendGrid API
class EmailService {
  final Dio _dio;
  final String _apiKey;
  final String _fromEmail = 'noreply@thinkhub.app';
  final String _fromName = 'ThinkHub';

  EmailService(this._apiKey) : _dio = Dio() {
    _dio.options.baseUrl = 'https://api.sendgrid.com/v3';
    _dio.options.headers = {
      'Authorization': 'Bearer $_apiKey',
      'Content-Type': 'application/json',
    };
  }

  /// Send email via SendGrid API
  Future<bool> _sendEmail({
    required String to,
    required String subject,
    required String htmlContent,
    required String textContent,
  }) async {
    if (_apiKey == 'YOUR_SENDGRID_API_KEY_HERE') {
      print('⚠️  SendGrid not configured. Email not sent.');
      return false;
    }

    try {
      final response = await _dio.post(
        '/mail/send',
        data: {
          'personalizations': [
            {
              'to': [
                {'email': to},
              ],
              'subject': subject,
            },
          ],
          'from': {'email': _fromEmail, 'name': _fromName},
          'content': [
            {'type': 'text/plain', 'value': textContent},
            {'type': 'text/html', 'value': htmlContent},
          ],
        },
      );

      return response.statusCode == 202;
    } catch (e) {
      print('Error sending email: $e');
      return false;
    }
  }

  /// Send task deadline reminder
  Future<bool> sendTaskDeadlineReminder({
    required User user,
    required Task task,
    required String groupName,
  }) async {
    final daysUntilDue = task.dueDate?.difference(DateTime.now()).inDays ?? 0;
    final urgency = daysUntilDue <= 1 ? 'urgent' : 'upcoming';

    final htmlContent = '''
<!DOCTYPE html>
<html>
<head>
  <style>
    body { font-family: 'Inter', Arial, sans-serif; line-height: 1.6; color: #333; }
    .container { max-width: 600px; margin: 0 auto; padding: 20px; }
    .header { background: linear-gradient(135deg, #667EEA 0%, #764BA2 100%); 
              color: white; padding: 30px; border-radius: 8px 8px 0 0; }
    .content { background: #f9fafb; padding: 30px; border-radius: 0 0 8px 8px; }
    .task-card { background: white; padding: 20px; border-radius: 8px; 
                 border-left: 4px solid #F59E0B; margin: 20px 0; }
    .urgent { border-left-color: #EF4444; }
    .button { display: inline-block; background: #667EEA; color: white; 
              padding: 12px 24px; text-decoration: none; border-radius: 6px; 
              margin-top: 20px; }
    .footer { text-align: center; color: #6B7280; font-size: 12px; margin-top: 30px; }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <h1>⏰ Task Deadline Reminder</h1>
    </div>
    <div class="content">
      <p>Hi <strong>${user.name}</strong>,</p>
      <p>This is a friendly reminder about an ${urgency} task:</p>
      
      <div class="task-card ${urgency == 'urgent' ? 'urgent' : ''}">
        <h3>${task.title}</h3>
        <p>${task.description}</p>
        <p><strong>Group:</strong> $groupName</p>
        <p><strong>Due:</strong> ${task.dueDate != null ? _formatDate(task.dueDate!) : 'No deadline'}</p>
        <p><strong>Priority:</strong> ${task.priority.toString().split('.').last.toUpperCase()}</p>
      </div>
      
      ${daysUntilDue <= 1 ? '<p>🚨 <strong>This task is due soon!</strong> Complete it to keep your team on track.</p>' : '<p>Stay ahead of the deadline to support your team\'s progress.</p>'}
      
      <a href="thinkhub://task/${task.id}" class="button">View Task</a>
      
      <div class="footer">
        <p>ThinkHub - Collaboration Made Visible</p>
        <p>You're receiving this because you're part of an active group.</p>
      </div>
    </div>
  </div>
</body>
</html>
    ''';

    final textContent = '''
Task Deadline Reminder

Hi ${user.name},

This is a reminder about an ${urgency} task:

Task: ${task.title}
Description: ${task.description}
Group: $groupName
Due: ${task.dueDate != null ? _formatDate(task.dueDate!) : 'No deadline'}
Priority: ${task.priority.toString().split('.').last.toUpperCase()}

${daysUntilDue <= 1 ? '🚨 This task is due soon! Complete it to keep your team on track.' : 'Stay ahead of the deadline to support your team\'s progress.'}

---
ThinkHub - Collaboration Made Visible
    ''';

    return await _sendEmail(
      to: user.email,
      subject: '⏰ Task Deadline Reminder: ${task.title}',
      htmlContent: htmlContent,
      textContent: textContent,
    );
  }

  /// Send meetup reminder
  Future<bool> sendMeetupReminder({
    required User user,
    required Meetup meetup,
    required String groupName,
  }) async {
    final hoursUntil = meetup.dateTime.difference(DateTime.now()).inHours;

    final htmlContent = '''
<!DOCTYPE html>
<html>
<head>
  <style>
    body { font-family: 'Inter', Arial, sans-serif; line-height: 1.6; color: #333; }
    .container { max-width: 600px; margin: 0 auto; padding: 20px; }
    .header { background: linear-gradient(135deg, #10B981 0%, #059669 100%); 
              color: white; padding: 30px; border-radius: 8px 8px 0 0; }
    .content { background: #f9fafb; padding: 30px; border-radius: 0 0 8px 8px; }
    .meetup-card { background: white; padding: 20px; border-radius: 8px; 
                   border-left: 4px solid #10B981; margin: 20px 0; }
    .button { display: inline-block; background: #10B981; color: white; 
              padding: 12px 24px; text-decoration: none; border-radius: 6px; 
              margin-top: 20px; }
    .footer { text-align: center; color: #6B7280; font-size: 12px; margin-top: 30px; }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <h1>📍 Meetup Reminder</h1>
    </div>
    <div class="content">
      <p>Hi <strong>${user.name}</strong>,</p>
      <p>Don't forget about your upcoming meetup!</p>
      
      <div class="meetup-card">
        <h3>${meetup.title}</h3>
        <p>${meetup.description}</p>
        <p><strong>Group:</strong> $groupName</p>
        <p><strong>When:</strong> ${_formatDateTime(meetup.dateTime)}</p>
        <p><strong>Location:</strong> ${meetup.location}</p>
      </div>
      
      <p>⏰ Starting in approximately <strong>$hoursUntil hours</strong></p>
      
      <a href="thinkhub://meetup/${meetup.id}" class="button">View Details</a>
      
      <div class="footer">
        <p>ThinkHub - Collaboration Made Visible</p>
      </div>
    </div>
  </div>
</body>
</html>
    ''';

    final textContent = '''
Meetup Reminder

Hi ${user.name},

Don't forget about your upcoming meetup!

Title: ${meetup.title}
Description: ${meetup.description}
Group: $groupName
When: ${_formatDateTime(meetup.dateTime)}
Location: ${meetup.location}

⏰ Starting in approximately $hoursUntil hours

---
ThinkHub - Collaboration Made Visible
    ''';

    return await _sendEmail(
      to: user.email,
      subject: '📍 Meetup Reminder: ${meetup.title}',
      htmlContent: htmlContent,
      textContent: textContent,
    );
  }

  /// Send inactivity nudge
  Future<bool> sendInactivityNudge({
    required User user,
    required String groupName,
    required int daysSinceLastActivity,
  }) async {
    final htmlContent = '''
<!DOCTYPE html>
<html>
<head>
  <style>
    body { font-family: 'Inter', Arial, sans-serif; line-height: 1.6; color: #333; }
    .container { max-width: 600px; margin: 0 auto; padding: 20px; }
    .header { background: linear-gradient(135deg, #8B5CF6 0%, #6D28D9 100%); 
              color: white; padding: 30px; border-radius: 8px 8px 0 0; }
    .content { background: #f9fafb; padding: 30px; border-radius: 0 0 8px 8px; }
    .button { display: inline-block; background: #8B5CF6; color: white; 
              padding: 12px 24px; text-decoration: none; border-radius: 6px; 
              margin-top: 20px; }
    .footer { text-align: center; color: #6B7280; font-size: 12px; margin-top: 30px; }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <h1>👋 We Miss You!</h1>
    </div>
    <div class="content">
      <p>Hi <strong>${user.name}</strong>,</p>
      <p>We noticed you haven't been active in <strong>$groupName</strong> for $daysSinceLastActivity days.</p>
      <p>Your team is counting on you! Even a small update helps everyone stay aligned.</p>
      
      <p><strong>Quick ways to contribute:</strong></p>
      <ul>
        <li>✅ Update a task status</li>
        <li>💬 Drop a message in the chat</li>
        <li>📁 Share a resource</li>
        <li>📍 Confirm attendance for upcoming meetups</li>
      </ul>
      
      <a href="thinkhub://groups" class="button">Check Your Groups</a>
      
      <div class="footer">
        <p>ThinkHub - Collaboration Made Visible</p>
        <p>Soft accountability that works 🎯</p>
      </div>
    </div>
  </div>
</body>
</html>
    ''';

    final textContent = '''
We Miss You!

Hi ${user.name},

We noticed you haven't been active in $groupName for $daysSinceLastActivity days.

Your team is counting on you! Even a small update helps everyone stay aligned.

Quick ways to contribute:
- ✅ Update a task status
- 💬 Drop a message in the chat
- 📁 Share a resource
- 📍 Confirm attendance for upcoming meetups

---
ThinkHub - Collaboration Made Visible
Soft accountability that works 🎯
    ''';

    return await _sendEmail(
      to: user.email,
      subject: '👋 ${user.name}, your team in $groupName needs you',
      htmlContent: htmlContent,
      textContent: textContent,
    );
  }

  /// Send group health alert to group leader
  Future<bool> sendGroupHealthAlert({
    required User leader,
    required String groupName,
    required String healthStatus,
    required String recommendation,
  }) async {
    final htmlContent = '''
<!DOCTYPE html>
<html>
<head>
  <style>
    body { font-family: 'Inter', Arial, sans-serif; line-height: 1.6; color: #333; }
    .container { max-width: 600px; margin: 0 auto; padding: 20px; }
    .header { background: linear-gradient(135deg, #F59E0B 0%, #D97706 100%); 
              color: white; padding: 30px; border-radius: 8px 8px 0 0; }
    .content { background: #f9fafb; padding: 30px; border-radius: 0 0 8px 8px; }
    .alert-box { background: #FEF3C7; padding: 20px; border-radius: 8px; 
                 border-left: 4px solid #F59E0B; margin: 20px 0; }
    .button { display: inline-block; background: #F59E0B; color: white; 
              padding: 12px 24px; text-decoration: none; border-radius: 6px; 
              margin-top: 20px; }
    .footer { text-align: center; color: #6B7280; font-size: 12px; margin-top: 30px; }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <h1>⚠️ Group Health Alert</h1>
    </div>
    <div class="content">
      <p>Hi <strong>${leader.name}</strong>,</p>
      <p>Our AI has detected some concerns with <strong>$groupName</strong>:</p>
      
      <div class="alert-box">
        <h3>Health Status: ${healthStatus.toUpperCase()}</h3>
        <p><strong>AI Recommendation:</strong></p>
        <p>$recommendation</p>
      </div>
      
      <p>As the group leader, you can take action to improve team health:</p>
      <ul>
        <li>Schedule a check-in meeting</li>
        <li>Redistribute tasks if needed</li>
        <li>Reach out to inactive members</li>
        <li>Celebrate wins to boost morale</li>
      </ul>
      
      <a href="thinkhub://groups" class="button">View Group Dashboard</a>
      
      <div class="footer">
        <p>ThinkHub - Collaboration Made Visible</p>
      </div>
    </div>
  </div>
</body>
</html>
    ''';

    final textContent = '''
Group Health Alert

Hi ${leader.name},

Our AI has detected some concerns with $groupName:

Health Status: ${healthStatus.toUpperCase()}

AI Recommendation:
$recommendation

As the group leader, you can take action to improve team health:
- Schedule a check-in meeting
- Redistribute tasks if needed
- Reach out to inactive members
- Celebrate wins to boost morale

---
ThinkHub - Collaboration Made Visible
    ''';

    return await _sendEmail(
      to: leader.email,
      subject: '⚠️ Group Health Alert: $groupName',
      htmlContent: htmlContent,
      textContent: textContent,
    );
  }

  /// Format date helper
  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  /// Format datetime helper
  String _formatDateTime(DateTime dateTime) {
    return '${_formatDate(dateTime)} at ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
