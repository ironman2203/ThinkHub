import 'package:flutter/foundation.dart';
import '../../../core/models/ai_insight.dart';
import '../../../core/services/gemini_service.dart';
import '../../../core/config/env.dart';

class AIProvider extends ChangeNotifier {
  late final GeminiService _geminiService;
  List<AIInsight> _insights = [];
  UserStats? _userStats;
  bool _isLoading = false;
  bool _isAIEnabled = false;

  AIProvider() {
    _initializeAI();
  }

  void _initializeAI() {
    if (Env.geminiApiKey.isNotEmpty) {
      _geminiService = GeminiService(Env.geminiApiKey);
      _isAIEnabled = true;
      print('✅ Gemini AI initialized');
    } else {
      print('⚠️  AI features disabled');
    }
  }

  List<AIInsight> get insights => _insights;
  List<AIInsight> get unreadInsights =>
      _insights.where((i) => !i.isRead).toList();
  UserStats? get userStats => _userStats;
  bool get isLoading => _isLoading;
  bool get isAIEnabled => _isAIEnabled;

  Future<void> loadInsights(String userId) async {
    _isLoading = true;
    notifyListeners();

    if (_isAIEnabled) {
      try {
        // Generate AI insights based on user activity
        final generatedInsights = await _geminiService.generatePersonalInsights(
          userId: userId,
          completedTasks: 8,
          totalTasks: 20,
          daysSinceLastActivity: 3,
          groupAverageCompletion: 70.0,
        );
        _insights = [...generatedInsights, ..._getDummyInsights(userId)];
      } catch (e) {
        print('Error generating AI insights: $e');
        _insights = _getDummyInsights(userId);
      }
    } else {
      _insights = _getDummyInsights(userId);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadUserStats(String userId) async {
    _isLoading = true;
    notifyListeners();

    if (_isAIEnabled) {
      try {
        // Calculate productivity score using AI
        final score = await _geminiService.calculateProductivityScore(
          completedTasks: 12,
          totalTasks: 20,
          groupsJoined: 2,
          meetupsAttended: 5,
          totalMeetups: 8,
        );

        final strengths = await _geminiService.identifyStrengths(
          completedTasks: 12,
          totalTasks: 20,
          filesUploaded: 8,
          meetupsAttended: 5,
          messagesCount: 25,
        );

        final improvements = await _geminiService.identifyImprovementAreas(
          completedTasks: 12,
          totalTasks: 20,
          daysSinceLastActivity: 1,
          overdueTasksCount: 2,
        );

        _userStats = UserStats(
          completedTasks: 12,
          totalTasks: 20,
          groupsJoined: 2,
          meetupsAttended: 5,
          strengths: strengths,
          areasToImprove: improvements,
          productivityScore: score,
        );
      } catch (e) {
        print('Error calculating user stats: $e');
        _userStats = _getDummyStats();
      }
    } else {
      _userStats = _getDummyStats();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Generate smart greeting for home screen
  Future<String> generateSmartGreeting({
    required String userName,
    required int tasksDue,
    required int meetupsTomorrow,
    required int inactiveGroups,
  }) async {
    if (!_isAIEnabled) {
      return 'Good day, $userName 👋';
    }

    try {
      return await _geminiService.generateSmartGreeting(
        userName: userName,
        tasksDue: tasksDue,
        meetupsTomorrow: meetupsTomorrow,
        inactiveGroups: inactiveGroups,
      );
    } catch (e) {
      print('Error generating greeting: $e');
      return 'Good day, $userName 👋';
    }
  }

  Future<void> markInsightAsRead(String insightId) async {
    final index = _insights.indexWhere((i) => i.id == insightId);
    if (index != -1) {
      _insights[index] = AIInsight(
        id: _insights[index].id,
        userId: _insights[index].userId,
        type: _insights[index].type,
        title: _insights[index].title,
        message: _insights[index].message,
        data: _insights[index].data,
        isRead: true,
        createdAt: _insights[index].createdAt,
      );
      notifyListeners();
    }
  }

  List<AIInsight> _getDummyInsights(String userId) {
    return [
      AIInsight(
        id: '1',
        userId: userId,
        type: AIMessageType.nudge,
        title: 'Low Activity Alert',
        message:
            "You haven't contributed to Data Structures Study Group in 5 days. A small update helps the team.",
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      AIInsight(
        id: '2',
        userId: userId,
        type: AIMessageType.suggestion,
        title: 'Task Completion Insight',
        message:
            'You completed 40% fewer tasks than your group average this week. Would you like help prioritizing?',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      AIInsight(
        id: '3',
        userId: userId,
        type: AIMessageType.healthReport,
        title: 'Group Health: Web Programming Project',
        message:
            'Participation balance: Uneven. Recommendation: Redistribute tasks',
        data: {
          'groupId': '1',
          'activityLevel': 'medium',
          'participationBalance': 'uneven',
        },
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];
  }

  UserStats _getDummyStats() {
    return UserStats(
      completedTasks: 12,
      totalTasks: 20,
      groupsJoined: 2,
      meetupsAttended: 5,
      strengths: ['Research', 'Planning', 'Documentation'],
      areasToImprove: ['Task Completion', 'Communication'],
      productivityScore: ProductivityScore(
        overall: 72,
        taskCompletion: 60,
        collaboration: 80,
        meetupAttendance: 85,
        trend: 'down',
      ),
    );
  }
}
