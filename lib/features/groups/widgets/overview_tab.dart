import 'package:flutter/material.dart';
import '../../../core/models/group.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import 'package:intl/intl.dart';

class OverviewTab extends StatelessWidget {
  final Group group;

  const OverviewTab({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Group Description
          _buildSection(
            'Description',
            Text(
              group.description,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Objective
          _buildSection(
            'Objective',
            Text(
              group.objective,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Progress
          _buildSection(
            'Progress',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${group.progress.toStringAsFixed(0)}%',
                      style: AppTextStyles.h4.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    if (group.deadline != null)
                      Text(
                        'Due: ${DateFormat('MMM dd').format(group.deadline!)}',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: group.progress / 100,
                    minHeight: 12,
                    backgroundColor: AppColors.surface,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _getProgressColor(group.progress),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Members
          _buildSection(
            'Members (${group.members.length})',
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: group.members.length,
              itemBuilder: (context, index) {
                final member = group.members[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundImage: member.photoUrl != null
                        ? NetworkImage(member.photoUrl!)
                        : null,
                    child: member.photoUrl == null
                        ? Text(member.name[0].toUpperCase())
                        : null,
                  ),
                  title: Text(
                    member.name,
                    style: AppTextStyles.bodyLarge,
                  ),
                  subtitle: Text(
                    member.role == MemberRole.leader ? 'Leader' : 'Member',
                    style: AppTextStyles.caption.copyWith(
                      color: member.role == MemberRole.leader
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${member.contributionScore} pts',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.h4,
        ),
        const SizedBox(height: 12),
        content,
      ],
    );
  }

  Color _getProgressColor(double progress) {
    if (progress >= 75) return AppColors.success;
    if (progress >= 50) return AppColors.primary;
    if (progress >= 25) return AppColors.warning;
    return AppColors.error;
  }
}
