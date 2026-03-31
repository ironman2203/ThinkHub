import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/group.dart';
import '../models/task.dart';
import '../models/ai_insight.dart';

/// Service for integrating Google Gemini AI
/// Handles all AI-powered features in ThinkHub
class GeminiService {
  late final GenerativeModel _model;
  final String _apiKey;

  GeminiService(this._apiKey) {
    _model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: _apiKey,
    );
  }

  /// Generate smart greeting for home screen
  Future<String> generateSmartGreeting({
    required String userName,
    required int tasksDue,
    required int meetupsTomorrow,
    required int inactiveGroups,
  }) async {
    final prompt = '''
Generate a brief, friendly greeting for a student named $userName.
Context:
- Tasks due: $tasksDue
- Meetups tomorrow: $meetupsTomorrow
- Inactive groups: $inactiveGroups

Keep it under 20 words, encouraging but not pushy.
Format: "Good [time], $userName 👋 [brief observation]"
    ''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'Good day, $userName 👋';
    } catch (e) {
      return 'Good day, $userName 👋';
    }
  }

  /// Analyze individual student activity and generate insights
  Future<List<AIInsight>> generatePersonalInsights({
    required String userId,
    required int completedTasks,
    required int totalTasks,
    required int daysSinceLastActivity,
    required double groupAverageCompletion,
  }) async {
    final completionRate =
        totalTasks > 0 ? (completedTasks / totalTasks) * 100 : 0;
    final insights = <AIInsight>[];

    // Task completion insight
    if (completionRate < groupAverageCompletion - 20) {
      final prompt = '''
A student completed $completedTasks out of $totalTasks tasks (${completionRate.toStringAsFixed(0)}%).
Their group average is ${groupAverageCompletion.toStringAsFixed(0)}%.
Generate a supportive, non-judgmental suggestion (max 30 words) to help them improve.
Be encouraging, not critical.
      ''';

      try {
        final response = await _model.generateContent([Content.text(prompt)]);
        insights.add(AIInsight(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          userId: userId,
          type: AIMessageType.suggestion,
          title: 'Task Completion Insight',
          message: response.text ??
              'Consider breaking tasks into smaller steps to make progress easier.',
          createdAt: DateTime.now(),
        ));
      } catch (e) {
        // Fallback insight
        insights.add(AIInsight(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          userId: userId,
          type: AIMessageType.suggestion,
          title: 'Task Completion Insight',
          message:
              'You completed ${completionRate.toStringAsFixed(0)}% of tasks. Break larger tasks into smaller steps to improve!',
          createdAt: DateTime.now(),
        ));
      }
    }

    // Inactivity nudge
    if (daysSinceLastActivity >= 5) {
      insights.add(AIInsight(
        id: DateTime.now().millisecondsSinceEpoch.toString() + '1',
        userId: userId,
        type: AIMessageType.nudge,
        title: 'Low Activity Alert',
        message:
            "You haven't contributed in $daysSinceLastActivity days. A small update helps the team.",
        createdAt: DateTime.now(),
      ));
    }

    return insights;
  }

  /// Analyze group health and generate report
  Future<GroupHealth> analyzeGroupHealth({
    required Group group,
    required List<Task> tasks,
  }) async {
    // Calculate activity metrics
    final now = DateTime.now();
    final recentActivity = group.lastActivity.difference(now).inDays.abs();

    // Activity level
    HealthStatus activityLevel;
    if (recentActivity <= 1) {
      activityLevel = HealthStatus.healthy;
    } else if (recentActivity <= 3) {
      activityLevel = HealthStatus.warning;
    } else {
      activityLevel = HealthStatus.critical;
    }

    // Calculate participation balance
    final contributions =
        group.members.map((m) => m.contributionScore).toList();
    final avgContribution = contributions.isEmpty
        ? 0
        : contributions.reduce((a, b) => a + b) / contributions.length;
    final variance = contributions.isEmpty
        ? 0
        : contributions
                .map((c) => (c - avgContribution) * (c - avgContribution))
                .reduce((a, b) => a + b) /
            contributions.length;

    HealthStatus participationBalance;
    if (variance < 100) {
      participationBalance = HealthStatus.healthy;
    } else if (variance < 400) {
      participationBalance = HealthStatus.warning;
    } else {
      participationBalance = HealthStatus.critical;
    }

    // Generate AI recommendation
    String? recommendation;
    if (activityLevel != HealthStatus.healthy ||
        participationBalance != HealthStatus.healthy) {
      final prompt = '''
A student group has these issues:
- Activity level: ${activityLevel.toString().split('.').last}
- Participation balance: ${participationBalance.toString().split('.').last}
- Days since last activity: $recentActivity
- Contribution variance: ${variance.toStringAsFixed(0)}

Generate a brief (max 15 words), actionable recommendation for the group leader.
Be constructive and specific.
      ''';

      try {
        final response = await _model.generateContent([Content.text(prompt)]);
        recommendation = response.text;
      } catch (e) {
        recommendation =
            'Schedule a check-in meeting to realign and redistribute tasks.';
      }
    }

    // Identify inactive members
    final inactiveMembers = group.members
        .where((m) => now.difference(m.lastActive).inDays >= 3)
        .map((m) => m.userId)
        .toList();

    return GroupHealth(
      activityLevel: activityLevel,
      participationBalance: participationBalance,
      recommendation: recommendation,
      inactiveMembers: inactiveMembers,
    );
  }

  /// Calculate productivity score
  Future<ProductivityScore> calculateProductivityScore({
    required int completedTasks,
    required int totalTasks,
    required int groupsJoined,
    required int meetupsAttended,
    required int totalMeetups,
  }) async {
    // Calculate individual metrics
    final taskCompletion =
        totalTasks > 0 ? (completedTasks / totalTasks) * 100 : 0.0;

    final collaboration =
        groupsJoined > 0 ? (groupsJoined * 20.0).clamp(0, 100) : 0.0;

    final meetupAttendance =
        totalMeetups > 0 ? (meetupsAttended / totalMeetups) * 100 : 0.0;

    // Calculate overall score (weighted average)
    final overall =
        (taskCompletion * 0.4 + collaboration * 0.3 + meetupAttendance * 0.3);

    // Determine trend (you would compare with previous week in production)
    final trend = overall >= 70
        ? 'up'
        : overall >= 40
            ? 'stable'
            : 'down';

    return ProductivityScore(
      overall: overall,
      taskCompletion: taskCompletion,
      collaboration: collaboration.toDouble(),
      meetupAttendance: meetupAttendance,
      trend: trend,
    );
  }

  /// Identify user strengths based on activity patterns
  Future<List<String>> identifyStrengths({
    required int completedTasks,
    required int totalTasks,
    required int filesUploaded,
    required int meetupsAttended,
    required int messagesCount,
  }) async {
    final strengths = <String>[];

    final taskCompletionRate =
        totalTasks > 0 ? (completedTasks / totalTasks) : 0.0;

    if (taskCompletionRate >= 0.8) strengths.add('Task Completion');
    if (filesUploaded >= 5) strengths.add('Documentation');
    if (meetupsAttended >= 3) strengths.add('Active Participation');
    if (messagesCount >= 20) strengths.add('Communication');

    // Use AI to generate more nuanced strengths
    if (strengths.isEmpty) {
      strengths.add('Team Player');
    }

    return strengths;
  }

  /// Identify areas for improvement
  Future<List<String>> identifyImprovementAreas({
    required int completedTasks,
    required int totalTasks,
    required int daysSinceLastActivity,
    required int overdueTasksCount,
  }) async {
    final areas = <String>[];

    final taskCompletionRate =
        totalTasks > 0 ? (completedTasks / totalTasks) : 0.0;

    if (taskCompletionRate < 0.5) areas.add('Task Completion');
    if (daysSinceLastActivity >= 3) areas.add('Regular Participation');
    if (overdueTasksCount > 0) areas.add('Time Management');

    if (areas.isEmpty) {
      areas.add('Keep up the good work!');
    }

    return areas;
  }

  /// Generate contextual AI nudge
  Future<String> generateNudge({
    required String context,
    required Map<String, dynamic> data,
  }) async {
    final prompt = '''
Context: $context
Data: $data

Generate a brief, encouraging nudge (max 25 words) for a student.
Be helpful and supportive, not pushy or judgmental.
    ''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'Stay engaged with your team!';
    } catch (e) {
      return 'Stay engaged with your team!';
    }
  }
}
