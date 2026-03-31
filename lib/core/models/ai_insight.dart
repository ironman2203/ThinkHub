enum AIMessageType { insight, suggestion, nudge, healthReport }

class AIInsight {
  final String id;
  final String userId;
  final AIMessageType type;
  final String title;
  final String message;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime createdAt;
  
  AIInsight({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.message,
    this.data,
    this.isRead = false,
    required this.createdAt,
  });
  
  factory AIInsight.fromJson(Map<String, dynamic> json) {
    return AIInsight(
      id: json['id'],
      userId: json['userId'],
      type: AIMessageType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
      ),
      title: json['title'],
      message: json['message'],
      data: json['data'],
      isRead: json['isRead'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'type': type.toString().split('.').last,
      'title': title,
      'message': message,
      'data': data,
      'isRead': isRead,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class ProductivityScore {
  final double overall;
  final double taskCompletion;
  final double collaboration;
  final double meetupAttendance;
  final String trend; // 'up', 'down', 'stable'
  
  ProductivityScore({
    required this.overall,
    required this.taskCompletion,
    required this.collaboration,
    required this.meetupAttendance,
    required this.trend,
  });
  
  factory ProductivityScore.fromJson(Map<String, dynamic> json) {
    return ProductivityScore(
      overall: (json['overall'] ?? 0.0).toDouble(),
      taskCompletion: (json['taskCompletion'] ?? 0.0).toDouble(),
      collaboration: (json['collaboration'] ?? 0.0).toDouble(),
      meetupAttendance: (json['meetupAttendance'] ?? 0.0).toDouble(),
      trend: json['trend'] ?? 'stable',
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'overall': overall,
      'taskCompletion': taskCompletion,
      'collaboration': collaboration,
      'meetupAttendance': meetupAttendance,
      'trend': trend,
    };
  }
}

class UserStats {
  final int completedTasks;
  final int totalTasks;
  final int groupsJoined;
  final int meetupsAttended;
  final List<String> strengths;
  final List<String> areasToImprove;
  final ProductivityScore productivityScore;
  
  UserStats({
    required this.completedTasks,
    required this.totalTasks,
    required this.groupsJoined,
    required this.meetupsAttended,
    required this.strengths,
    required this.areasToImprove,
    required this.productivityScore,
  });
  
  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      completedTasks: json['completedTasks'] ?? 0,
      totalTasks: json['totalTasks'] ?? 0,
      groupsJoined: json['groupsJoined'] ?? 0,
      meetupsAttended: json['meetupsAttended'] ?? 0,
      strengths: List<String>.from(json['strengths'] ?? []),
      areasToImprove: List<String>.from(json['areasToImprove'] ?? []),
      productivityScore: ProductivityScore.fromJson(json['productivityScore'] ?? {}),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'completedTasks': completedTasks,
      'totalTasks': totalTasks,
      'groupsJoined': groupsJoined,
      'meetupsAttended': meetupsAttended,
      'strengths': strengths,
      'areasToImprove': areasToImprove,
      'productivityScore': productivityScore.toJson(),
    };
  }
}
