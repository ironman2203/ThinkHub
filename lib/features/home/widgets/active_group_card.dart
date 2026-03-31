import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/models/group.dart';

class ActiveGroupCard extends StatelessWidget {
  final Group group;
  final VoidCallback onTap;

  const ActiveGroupCard({
    super.key,
    required this.group,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 280,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with alert icon if needed
            Row(
              children: [
                Expanded(
                  child: Text(
                    group.name,
                    style: AppTextStyles.h5,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (group.health.activityLevel != HealthStatus.healthy ||
                    group.health.participationBalance != HealthStatus.healthy)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: AppColors.warning,
                    ),
                  ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            // Subject tag
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                group.subject,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            
            const Spacer(),
            
            // Progress bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progress',
                      style: AppTextStyles.caption,
                    ),
                    Text(
                      '${(group.progress * 100).toInt()}%',
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearPercentIndicator(
                  padding: EdgeInsets.zero,
                  lineHeight: 6,
                  percent: group.progress,
                  backgroundColor: AppColors.surface,
                  progressColor: _getProgressColor(group.progress),
                  barRadius: const Radius.circular(3),
                  animation: true,
                  animationDuration: 800,
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Next deadline or last activity
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    group.deadline != null
                        ? 'Due ${_formatDate(group.deadline!)}'
                        : 'Last active ${_formatDate(group.lastActivity)}',
                    style: AppTextStyles.caption,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getProgressColor(double progress) {
    if (progress >= 0.7) return AppColors.success;
    if (progress >= 0.4) return AppColors.warning;
    return AppColors.error;
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now);
    
    if (difference.inDays == 0) return 'today';
    if (difference.inDays == 1) return 'tomorrow';
    if (difference.inDays == -1) return 'yesterday';
    if (difference.inDays > 0 && difference.inDays < 7) {
      return 'in ${difference.inDays} days';
    }
    if (difference.inDays < 0 && difference.inDays > -7) {
      return '${-difference.inDays} days ago';
    }
    return '${date.day}/${date.month}';
  }
}
