import 'package:flutter/material.dart';
import '../../../core/models/group.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class AIMonitorTab extends StatelessWidget {
  final Group group;

  const AIMonitorTab({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Health Status
          _buildHealthCard(),
          const SizedBox(height: 16),

          // AI Recommendation
          if (group.health.recommendation != null) ...[
            _buildRecommendationCard(),
            const SizedBox(height: 16),
          ],

          // Inactive Members
          if (group.health.inactiveMembers.isNotEmpty) ...[
            _buildInactiveMembersCard(),
          ],
        ],
      ),
    );
  }

  Widget _buildHealthCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Group Health',
              style: AppTextStyles.h4,
            ),
            const SizedBox(height: 16),
            _buildHealthRow(
              'Activity Level',
              group.health.activityLevel,
            ),
            const SizedBox(height: 12),
            _buildHealthRow(
              'Participation Balance',
              group.health.participationBalance,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthRow(String label, HealthStatus status) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (status) {
      case HealthStatus.healthy:
        statusColor = AppColors.success;
        statusText = 'Healthy';
        statusIcon = Icons.check_circle;
        break;
      case HealthStatus.warning:
        statusColor = AppColors.warning;
        statusText = 'Warning';
        statusIcon = Icons.warning;
        break;
      case HealthStatus.critical:
        statusColor = AppColors.error;
        statusText = 'Critical';
        statusIcon = Icons.error;
        break;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyLarge,
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                statusIcon,
                size: 16,
                color: statusColor,
              ),
              const SizedBox(width: 4),
              Text(
                statusText,
                style: AppTextStyles.label.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationCard() {
    return Card(
      color: AppColors.primary.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.lightbulb_outline,
              color: AppColors.primary,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI Recommendation',
                    style: AppTextStyles.h5.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    group.health.recommendation!,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInactiveMembersCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Inactive Members (${group.health.inactiveMembers.length})',
              style: AppTextStyles.h4,
            ),
            const SizedBox(height: 12),
            Text(
              'These members haven\'t been active in the past 3 days:',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            ...group.health.inactiveMembers.map(
              (memberId) {
                final member = group.members.firstWhere(
                  (m) => m.userId == memberId,
                  orElse: () => group.members.first,
                );
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundImage: member.photoUrl != null
                            ? NetworkImage(member.photoUrl!)
                            : null,
                        child: member.photoUrl == null
                            ? Text(member.name[0].toUpperCase())
                            : null,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        member.name,
                        style: AppTextStyles.bodyMedium,
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
