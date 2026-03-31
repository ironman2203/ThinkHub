enum GroupType { study, project, research, brainstorming }

enum MemberRole { leader, member }

class Group {
  final String id;
  final String name;
  final String description;
  final GroupType type;
  final String subject;
  final List<GroupMember> members;
  final String objective;
  final double progress;
  final DateTime? deadline;
  final DateTime createdAt;
  final DateTime lastActivity;
  final GroupHealth health;
  
  Group({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.subject,
    required this.members,
    required this.objective,
    this.progress = 0.0,
    this.deadline,
    required this.createdAt,
    required this.lastActivity,
    required this.health,
  });
  
  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      type: GroupType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
      ),
      subject: json['subject'],
      members: (json['members'] as List)
          .map((m) => GroupMember.fromJson(m))
          .toList(),
      objective: json['objective'],
      progress: (json['progress'] ?? 0.0).toDouble(),
      deadline: json['deadline'] != null ? DateTime.parse(json['deadline']) : null,
      createdAt: DateTime.parse(json['createdAt']),
      lastActivity: DateTime.parse(json['lastActivity']),
      health: GroupHealth.fromJson(json['health']),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.toString().split('.').last,
      'subject': subject,
      'members': members.map((m) => m.toJson()).toList(),
      'objective': objective,
      'progress': progress,
      'deadline': deadline?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'lastActivity': lastActivity.toIso8601String(),
      'health': health.toJson(),
    };
  }
}

class GroupMember {
  final String userId;
  final String name;
  final String? photoUrl;
  final MemberRole role;
  final DateTime joinedAt;
  final DateTime lastActive;
  final int contributionScore;
  
  GroupMember({
    required this.userId,
    required this.name,
    this.photoUrl,
    required this.role,
    required this.joinedAt,
    required this.lastActive,
    this.contributionScore = 0,
  });
  
  factory GroupMember.fromJson(Map<String, dynamic> json) {
    return GroupMember(
      userId: json['userId'],
      name: json['name'],
      photoUrl: json['photoUrl'],
      role: MemberRole.values.firstWhere(
        (e) => e.toString().split('.').last == json['role'],
      ),
      joinedAt: DateTime.parse(json['joinedAt']),
      lastActive: DateTime.parse(json['lastActive']),
      contributionScore: json['contributionScore'] ?? 0,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'photoUrl': photoUrl,
      'role': role.toString().split('.').last,
      'joinedAt': joinedAt.toIso8601String(),
      'lastActive': lastActive.toIso8601String(),
      'contributionScore': contributionScore,
    };
  }
}

enum HealthStatus { healthy, warning, critical }

class GroupHealth {
  final HealthStatus activityLevel;
  final HealthStatus participationBalance;
  final String? recommendation;
  final List<String> inactiveMembers;
  
  GroupHealth({
    required this.activityLevel,
    required this.participationBalance,
    this.recommendation,
    this.inactiveMembers = const [],
  });
  
  factory GroupHealth.fromJson(Map<String, dynamic> json) {
    return GroupHealth(
      activityLevel: HealthStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['activityLevel'],
      ),
      participationBalance: HealthStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['participationBalance'],
      ),
      recommendation: json['recommendation'],
      inactiveMembers: List<String>.from(json['inactiveMembers'] ?? []),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'activityLevel': activityLevel.toString().split('.').last,
      'participationBalance': participationBalance.toString().split('.').last,
      'recommendation': recommendation,
      'inactiveMembers': inactiveMembers,
    };
  }
}
