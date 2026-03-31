import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/models/group.dart';

class AIMonitorTab extends StatelessWidget {
  final Group group;

  const AIMonitorTab({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AI Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.aiPrimary.withOpacity(0.1),
                  AppColors.aiPrimary.withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.aiPrimary.withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.aiPrimary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.psychology_outlined,
                    color: AppColors.aiPrimary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Group Monitor',
                        style: AppTextStyles.h5.copyWith(
                          color: AppColors.aiPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Insights • Suggestions • Health',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.aiPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Group Health Report
          const Text('Group Health', style: AppTextStyles.h5),
          const SizedBox(height: 12),
          
          _HealthIndicator(
            label: 'Activity Level',
            status: group.health.activityLevel,
          ),
          const SizedBox(height: 12),
          
          _HealthIndicator(
            label: 'Participation Balance',
            status: group.health.participationBalance,
          ),
          
          const SizedBox(height: 24),
          
          // AI Recommendation
          if (group.health.recommendation != null) ...[
            const Text('AI Recommendation', style: AppTextStyles.h5),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.aiBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.aiPrimary.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.tips_and_updates_outlined,
                    color: AppColors.aiPrimary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      group.health.recommendation!,
                      style: AppTextStyles.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
          
          // Member Activity
          const Text('Member Activity', style: AppTextStyles.h5),
          const SizedBox(height: 12),
          
          ...group.members.map((member) {
            final isInactive = group.health.inactiveMembers.contains(member.userId);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isInactive
                      ? AppColors.warning.withOpacity(0.5)
                      : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Text(
                      member.name[0].toUpperCase(),
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(member.name, style: AppTextStyles.label),
                        Text(
                          'Contribution: ${member.contributionScore}%',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  if (isInactive)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Inactive',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}

class _HealthIndicator extends StatelessWidget {
  final String label;
  final HealthStatus status;

  const _HealthIndicator({
    required this.label,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;
    String statusText;

    switch (status) {
      case HealthStatus.healthy:
        color = AppColors.success;
        icon = Icons.check_circle;
        statusText = 'Healthy';
        break;
      case HealthStatus.warning:
        color = AppColors.warning;
        icon = Icons.warning_amber_rounded;
        statusText = 'Warning';
        break;
      case HealthStatus.critical:
        color = AppColors.error;
        icon = Icons.error;
        statusText = 'Critical';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: AppTextStyles.label),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              statusText,
              style: AppTextStyles.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
